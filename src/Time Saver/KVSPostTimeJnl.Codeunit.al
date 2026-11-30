codeunit 70305 "KVS Post Time Jnl."
{
    Permissions = tabledata "KVS Time Entry" = rm,
                  tabledata "KVS Project Time Jnl. Line" = rd,
                  tabledata "KVS Project Time Entry" = ri,
                  tabledata "KVS Project Time Register" = ri;

    // Posts the Complete lines of one batch. Each line becomes a KVS Project Time
    // Entry, its source time entries are closed and stamped with that entry, and the
    // line is removed. Open and Reviewing lines stay in the journal. Every line is
    // checked before anything is written, and it all runs as one transaction: the
    // batch posts in full or not at all.

    var
        Register: Record "KVS Project Time Register";
        NothingErr: Label 'There are no Complete lines to post in batch %1.', Comment = '%1 = batch name';
        NotReadyErr: Label 'Nothing was posted. Line %1 cannot be posted: %2.', Comment = '%1 = line no., %2 = reason';
        ConfirmQst: Label 'Post %1 Complete line(s) (%2 hrs) from batch %3?', Comment = '%1 = number of lines, %2 = hours spent, %3 = batch name';
        DoneMsg: Label '%1 line(s) posted as project time entries %2 to %3.', Comment = '%1 = number of lines, %2 = first entry no., %3 = last entry no.';

    /// <summary>
    /// Posts the Complete lines in BatchName. Returns false if the user said no.
    /// </summary>
    procedure PostBatch(BatchName: Code[10]): Boolean
    var
        JnlLine: Record "KVS Project Time Jnl. Line";
        LineNos: List of [Integer];
        LineNo: Integer;
        Reason: Text;
        TotalHrs: Decimal;
        FirstEntryNo: Integer;
        EntryNo: Integer;
    begin
        JnlLine.SetRange("Batch Name", BatchName);
        JnlLine.SetRange("Review Status", JnlLine."Review Status"::Complete);
        if JnlLine.IsEmpty() then
            Error(NothingErr, BatchName);

        // Check every line before writing anything - something may have changed
        // since it was marked Complete.
        JnlLine.FindSet();
        repeat
            if not JnlLine.CanComplete(Reason) then
                Error(NotReadyErr, JnlLine."Line No.", Reason);
            TotalHrs += JnlLine."Time Spent (Hrs)";
            LineNos.Add(JnlLine."Line No.");
        until JnlLine.Next() = 0;

        if not Confirm(ConfirmQst, true, LineNos.Count(), TotalHrs, BatchName) then
            exit(false);

        InitRegister(BatchName);
        foreach LineNo in LineNos do begin
            JnlLine.Get(BatchName, LineNo);
            Register."Total Hrs Spent" += JnlLine."Time Spent (Hrs)";
            Register."Total Hrs to Bill" += JnlLine."Time To Bill (Hrs)";
            EntryNo := PostLine(JnlLine);
            if FirstEntryNo = 0 then
                FirstEntryNo := EntryNo;
        end;
        Register."From Entry No." := FirstEntryNo;
        Register."To Entry No." := EntryNo;
        Register."No. of Entries" := LineNos.Count();
        Register.Insert();

        Message(DoneMsg, LineNos.Count(), FirstEntryNo, EntryNo);
        exit(true);
    end;

    local procedure PostLine(var JnlLine: Record "KVS Project Time Jnl. Line"): Integer
    var
        PostedEntry: Record "KVS Project Time Entry";
    begin
        PostedEntry.Init();
        PostedEntry."Entry Type" := JnlLine."Entry Type";
        PostedEntry."Resource No." := JnlLine."Resource No.";
        PostedEntry."Date" := JnlLine."Date";
        PostedEntry."Week Start Date" := JnlLine."Week Start Date";
        PostedEntry."Week No." := JnlLine."Week No.";
        PostedEntry."Customer No." := JnlLine."Customer No.";
        PostedEntry."Project No." := JnlLine."Project No.";
        PostedEntry."Project Task No." := JnlLine."Project Task No.";
        PostedEntry."Work Type Code" := JnlLine."Work Type Code";
        PostedEntry."Work Item" := JnlLine."Work Item";
        PostedEntry."Task Type" := JnlLine."Task Type";
        PostedEntry."Project Stage" := JnlLine."Project Stage";
        PostedEntry."Time Spent (Mins)" := JnlLine."Time Spent (Mins)";
        PostedEntry."Time Spent (Hrs)" := JnlLine."Time Spent (Hrs)";
        PostedEntry."Time Spent (Days)" := JnlLine."Time Spent (Days)";
        PostedEntry."Time To Bill (Mins)" := JnlLine."Time To Bill (Mins)";
        PostedEntry."Time To Bill (Hrs)" := JnlLine."Time To Bill (Hrs)";
        PostedEntry."Time To Bill (Days)" := JnlLine."Time To Bill (Days)";
        PostedEntry.Billable := JnlLine.Billable;
        PostedEntry."Work Description" := JnlLine."Work Description";
        PostedEntry."Invoice Description" := JnlLine."Invoice Description";
        PostedEntry."Earliest Start Time" := JnlLine."Earliest Start Time";
        PostedEntry."Posted On" := CurrentDateTime();
        PostedEntry."Posted By" := CopyStr(UserId(), 1, MaxStrLen(PostedEntry."Posted By"));
        PostedEntry."Source Batch Name" := JnlLine."Batch Name";
        PostedEntry."Register No." := Register."No.";
        PostedEntry.Insert(true);

        CloseSourceEntries(JnlLine, PostedEntry."Entry No.");

        // Delete(false): the entries are closed, not released, and the line is
        // Complete, which the delete trigger would refuse.
        JnlLine.Delete(false);
        exit(PostedEntry."Entry No.");
    end;

    local procedure InitRegister(BatchName: Code[10])
    var
        LastRegister: Record "KVS Project Time Register";
    begin
        Clear(Register);
        if LastRegister.FindLast() then
            Register."No." := LastRegister."No." + 1
        else
            Register."No." := 1;
        Register."Batch Name" := BatchName;
        Register."Posted On" := CurrentDateTime();
        Register."Posted By" := CopyStr(UserId(), 1, MaxStrLen(Register."Posted By"));
    end;

    local procedure CloseSourceEntries(JnlLine: Record "KVS Project Time Jnl. Line"; PostedEntryNo: Integer)
    var
        TimeEntry: Record "KVS Time Entry";
        ToClose: Record "KVS Time Entry";
    begin
        // The journal batch and line numbers are left on the entry as history: they
        // say which line it was grouped into, and Closed stops them being reused.
        TimeEntry.SetCurrentKey("Jnl. Batch Name", "Jnl. Line No.");
        TimeEntry.SetRange("Jnl. Batch Name", JnlLine."Batch Name");
        TimeEntry.SetRange("Jnl. Line No.", JnlLine."Line No.");
        TimeEntry.SetRange(Closed, false);
        if TimeEntry.FindSet() then
            repeat
                ToClose := TimeEntry;
                ToClose.Closed := true;
                ToClose."Project Time Entry No." := PostedEntryNo;
                ToClose.Modify();
            until TimeEntry.Next() = 0;
    end;
}
