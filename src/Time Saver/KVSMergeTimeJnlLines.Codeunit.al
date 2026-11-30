codeunit 70304 "KVS Merge Time Jnl. Lines"
{
    Permissions = tabledata "KVS Time Entry" = rm,
                  tabledata "KVS Project Time Jnl. Line" = rmd;

    // Merges selected journal lines into the first of them (lowest line number).
    // The lines must agree on everything that decides where the time goes and who
    // pays for it; anything that differs is corrected on the lines first. The first
    // line's descriptions are kept. Source entries move to the surviving line, so
    // the drill-down still shows them all, and deleting the merged line later
    // releases every one of them for Create Lines to regroup - which is the undo.

    var
        TooFewErr: Label 'Select at least two lines to merge.';
        CompleteErr: Label 'Line %1 is marked Complete. Reopen it before merging.', Comment = '%1 = line no.';
        MismatchErr: Label 'These lines cannot be merged because %1 differs: line %2 has "%3", line %4 has "%5". Make them the same first.', Comment = '%1 = field caption, %2 = first line no., %3 = its value, %4 = other line no., %5 = its value';
        ConfirmQst: Label 'Merge %1 lines into line %2?\\Work Description:\%3\\Invoice Description:\%4', Comment = '%1 = number of lines, %2 = surviving line no., %3 = work description, %4 = invoice description';
        BlankTxt: Label '(blank)';
        DoneMsg: Label '%1 lines merged into line %2.', Comment = '%1 = number of lines, %2 = surviving line no.';

    /// <summary>
    /// Merges the lines in SelectedLines. Returns false if the user said no.
    /// </summary>
    procedure Merge(var SelectedLines: Record "KVS Project Time Jnl. Line"): Boolean
    var
        Survivor: Record "KVS Project Time Jnl. Line";
        Other: Record "KVS Project Time Jnl. Line";
        LineCount: Integer;
        TotalSpentMins: Integer;
        TotalToBillMins: Integer;
        EarliestStart: Time;
        ToDelete: List of [Integer];
        OtherLineNo: Integer;
    begin
        SelectedLines.SetCurrentKey("Batch Name", "Line No.");
        LineCount := SelectedLines.Count();
        if LineCount < 2 then
            Error(TooFewErr);

        SelectedLines.FindFirst();
        Survivor := SelectedLines;

        // Check everything before touching anything.
        SelectedLines.FindSet();
        repeat
            CheckMatches(Survivor, SelectedLines);
            TotalSpentMins += SelectedLines."Time Spent (Mins)";
            TotalToBillMins += SelectedLines."Time To Bill (Mins)";
            if (SelectedLines."Earliest Start Time" <> 0T) and
               ((EarliestStart = 0T) or (SelectedLines."Earliest Start Time" < EarliestStart))
            then
                EarliestStart := SelectedLines."Earliest Start Time";
        until SelectedLines.Next() = 0;

        if not Confirm(ConfirmQst, true,
            LineCount,
            Survivor."Line No.",
            TextOrBlank(Survivor."Work Description"),
            TextOrBlank(Survivor."Invoice Description"))
        then
            exit(false);

        // Move the source entries first. Deleting a line releases whatever still
        // points at it, so the order matters.
        SelectedLines.FindSet();
        repeat
            if SelectedLines."Line No." <> Survivor."Line No." then begin
                MoveSourceEntries(SelectedLines, Survivor."Line No.");
                ToDelete.Add(SelectedLines."Line No.");
            end;
        until SelectedLines.Next() = 0;

        // Deleted outside the loop over the selection, so the loop is not reading a
        // set it is changing.
        foreach OtherLineNo in ToDelete do
            if Other.Get(Survivor."Batch Name", OtherLineNo) then
                // Delete(false): the entries have already moved, and the lines may be
                // Reviewing, which the delete trigger would refuse.
                Other.Delete(false);

        Survivor.Get(Survivor."Batch Name", Survivor."Line No.");
        Survivor."Time Spent (Mins)" := TotalSpentMins;
        Survivor."Earliest Start Time" := EarliestStart;
        Survivor.Validate("Time To Bill (Mins)", TotalToBillMins);
        Survivor.RecalcTimeSpent();
        // Merging is working on the line.
        Survivor."Review Status" := Survivor."Review Status"::Reviewing;
        Survivor.Modify(true);

        Message(DoneMsg, LineCount, Survivor."Line No.");
        exit(true);
    end;

    local procedure CheckMatches(Survivor: Record "KVS Project Time Jnl. Line"; Other: Record "KVS Project Time Jnl. Line")
    begin
        if Other."Review Status" = Other."Review Status"::Complete then
            Error(CompleteErr, Other."Line No.");
        if Survivor."Entry Type" <> Other."Entry Type" then
            MismatchError(Survivor, Other, Survivor.FieldCaption("Entry Type"), Format(Survivor."Entry Type"), Format(Other."Entry Type"));
        if Survivor."Date" <> Other."Date" then
            MismatchError(Survivor, Other, Survivor.FieldCaption("Date"), Format(Survivor."Date"), Format(Other."Date"));
        if Survivor."Resource No." <> Other."Resource No." then
            MismatchError(Survivor, Other, Survivor.FieldCaption("Resource No."), Survivor."Resource No.", Other."Resource No.");
        if Survivor."Project No." <> Other."Project No." then
            MismatchError(Survivor, Other, Survivor.FieldCaption("Project No."), Survivor."Project No.", Other."Project No.");
        if Survivor."Project Task No." <> Other."Project Task No." then
            MismatchError(Survivor, Other, Survivor.FieldCaption("Project Task No."), Survivor."Project Task No.", Other."Project Task No.");
        if Survivor."Work Type Code" <> Other."Work Type Code" then
            MismatchError(Survivor, Other, Survivor.FieldCaption("Work Type Code"), Survivor."Work Type Code", Other."Work Type Code");
        if Survivor.Billable <> Other.Billable then
            MismatchError(Survivor, Other, Survivor.FieldCaption(Billable), Format(Survivor.Billable), Format(Other.Billable));
    end;

    local procedure MismatchError(Survivor: Record "KVS Project Time Jnl. Line"; Other: Record "KVS Project Time Jnl. Line"; Caption: Text; SurvivorValue: Text; OtherValue: Text)
    begin
        Error(MismatchErr, Caption, Survivor."Line No.", TextOrBlank(SurvivorValue), Other."Line No.", TextOrBlank(OtherValue));
    end;

    local procedure MoveSourceEntries(FromLine: Record "KVS Project Time Jnl. Line"; ToLineNo: Integer)
    var
        TimeEntry: Record "KVS Time Entry";
        Moved: Record "KVS Time Entry";
    begin
        TimeEntry.SetCurrentKey("Jnl. Batch Name", "Jnl. Line No.");
        TimeEntry.SetRange("Jnl. Batch Name", FromLine."Batch Name");
        TimeEntry.SetRange("Jnl. Line No.", FromLine."Line No.");
        // Closed entries from an earlier posting can share this batch and line number.
        // They belong to a posted entry and must never be moved onto a live line.
        TimeEntry.SetRange(Closed, false);
        if TimeEntry.FindSet() then
            repeat
                Moved := TimeEntry;
                Moved."Jnl. Line No." := ToLineNo;
                Moved.Modify();
            until TimeEntry.Next() = 0;
    end;

    local procedure TextOrBlank(Value: Text): Text
    begin
        if Value = '' then
            exit(BlankTxt);
        exit(Value);
    end;

}
