codeunit 70300 "KVS Create Time Jnl. Lines"
{
    Permissions = tabledata "KVS Time Entry" = rm,
                  tabledata "KVS Project Time Jnl. Line" = rimd,
                  tabledata "KVS Time Grouping Rule" = rimd,
                  tabledata "KVS Time Saver Setup" = rim;

    var
        Setup: Record "KVS Time Saver Setup";
        SetupLoaded: Boolean;
        NoEntriesMsg: Label 'No unprocessed time entries were found in that date range.';
        ResultMsg: Label '%1 journal line(s) created from %2 time entries.', Comment = '%1 = number of journal lines created, %2 = number of source time entries';
        NoRulesErr: Label 'No grouping rule is marked Include in Key. Set at least one on the Time Grouping Rules page.';
        DatesErr: Label 'The end date is earlier than the start date.';
        NoBatchErr: Label 'Choose a journal batch to create the lines in.';

    /// <summary>
    /// Groups unprocessed time entries into journal lines. Only entries that are not
    /// closed and not already in a journal are picked up, so the routine is safe to
    /// run again after more time has been imported for the same week.
    /// </summary>
    procedure CreateLines(BatchName: Code[10]; FromDate: Date; ToDate: Date) LinesCreated: Integer
    var
        TimeEntry: Record "KVS Time Entry";
        Shape: Record "KVS Project Time Jnl. Line";
        TempLine: Record "KVS Project Time Jnl. Line" temporary;
        JnlLine: Record "KVS Project Time Jnl. Line";
        Rule: Record "KVS Time Grouping Rule";
        KeyToLine: Dictionary of [Text, Integer];
        EntryToLine: Dictionary of [Integer, Integer];
        TempToReal: Dictionary of [Integer, Integer];
        Descriptions: Dictionary of [Integer, List of [Text]];
        EmptyList: List of [Text];
        GroupKey: Text;
        TempLineNo: Integer;
        NextLineNo: Integer;
        EffDate: Date;
        EntriesRead: Integer;
        SourceEntryNo: Integer;
        FullDescription: Text;
    begin
        if ToDate < FromDate then
            Error(DatesErr);
        if BatchName = '' then
            Error(NoBatchErr);

        LoadSetup();

        Rule.SetRange("Include in Key", true);
        if Rule.IsEmpty() then
            Error(NoRulesErr);

        // Not closed and not already in a journal. Widened by a day either side because
        // the day boundary can move an early-hours entry back to the previous date.
        TimeEntry.SetCurrentKey(Closed, "Jnl. Batch Name", "Entry Type", "Date");
        TimeEntry.SetRange(Closed, false);
        TimeEntry.SetRange("Jnl. Batch Name", '');
        // Expenses and mileage are imported and held, but have nowhere to go until
        // their own fields and handling exist. They stay unprocessed and visible.
        TimeEntry.SetRange("Entry Type", Enum::"KVS Entry Type"::Time);
        TimeEntry.SetRange("Date", FromDate, ToDate + 1);
        if TimeEntry.FindSet() then
            repeat
                EffDate := EffectiveDate(TimeEntry);
                if (EffDate >= FromDate) and (EffDate <= ToDate) and not IsExcluded(TimeEntry) then begin
                    EntriesRead += 1;
                    BuildShape(TimeEntry, EffDate, Shape);
                    GroupKey := BuildKey(TimeEntry, EffDate);

                    if KeyToLine.ContainsKey(GroupKey) then begin
                        TempLineNo := KeyToLine.Get(GroupKey);
                        TempLine.Get(BatchName, TempLineNo);
                    end else begin
                        TempLineNo := KeyToLine.Count() + 1;
                        TempLine.Init();
                        TempLine.TransferFields(Shape, true);
                        TempLine."Batch Name" := BatchName;
                        TempLine."Line No." := TempLineNo;
                        TempLine.Insert();
                        KeyToLine.Add(GroupKey, TempLineNo);
                        Clear(EmptyList);
                        Descriptions.Add(TempLineNo, EmptyList);
                    end;

                    TempLine."Time Spent (Mins)" += TimeEntry."Duration (Mins)";
                    if (TempLine."Earliest Start Time" = 0T) or
                       ((TimeEntry."Start Time" <> 0T) and (TimeEntry."Start Time" < TempLine."Earliest Start Time"))
                    then
                        TempLine."Earliest Start Time" := TimeEntry."Start Time";
                    TempLine.Modify();

                    AddDescription(Descriptions, TempLineNo, TimeEntry.Description);
                    EntryToLine.Add(TimeEntry."Entry No.", TempLineNo);
                end;
            until TimeEntry.Next() = 0;

        if EntriesRead = 0 then begin
            Message(NoEntriesMsg);
            exit(0);
        end;

        NextLineNo := LastLineNo(BatchName);

        TempLine.Reset();
        if TempLine.FindSet() then
            repeat
                NextLineNo += 10000;
                JnlLine.Init();
                JnlLine.TransferFields(TempLine, true);
                JnlLine."Batch Name" := BatchName;
                JnlLine."Line No." := NextLineNo;
                FullDescription := JoinDescriptions(Descriptions, TempLine."Line No.");
                JnlLine."Work Description" := CopyStr(FullDescription, 1, MaxStrLen(JnlLine."Work Description"));
                JnlLine."Work Desc. Truncated" := StrLen(FullDescription) > MaxStrLen(JnlLine."Work Description");
                // Hours come off the summed minutes, never from adding decimals up.
                JnlLine."Time Spent (Hrs)" := Round(JnlLine."Time Spent (Mins)" / 60, 0.01);
                // Only billable time has anything to bill.
                if JnlLine.Billable then begin
                    JnlLine."Time To Bill (Mins)" := JnlLine."Time Spent (Mins)";
                    JnlLine."Time To Bill (Hrs)" := JnlLine."Time Spent (Hrs)";
                end;
                JnlLine."Invoice Description" := DefaultInvoiceDescription(JnlLine);
                JnlLine.UpdateWeekFields();
                SetDays(JnlLine);
                JnlLine.Insert(true);
                TempToReal.Add(TempLine."Line No.", JnlLine."Line No.");
                LinesCreated += 1;
            until TempLine.Next() = 0;

        foreach SourceEntryNo in EntryToLine.Keys() do
            if TimeEntry.Get(SourceEntryNo) then begin
                TimeEntry."Jnl. Batch Name" := BatchName;
                TimeEntry."Jnl. Line No." := TempToReal.Get(EntryToLine.Get(SourceEntryNo));
                TimeEntry.Modify();
            end;

        Message(ResultMsg, LinesCreated, EntriesRead);
    end;

    /// <summary>
    /// Seeds the grouping rules. Date, project code, budget code, category (work
    /// type) and billable form the key; the containers, task and user are listed
    /// but left out.
    /// </summary>
    procedure InsertDefaultGroupingRules()
    begin
        AddRule(Enum::"KVS Time Group Field"::"Entry Date", true, 10);
        AddRule(Enum::"KVS Time Group Field"::"Source Project Code", true, 20);
        AddRule(Enum::"KVS Time Group Field"::"Source Budget Code", true, 30);
        AddRule(Enum::"KVS Time Group Field"::"Source Category", true, 40);
        AddRule(Enum::"KVS Time Group Field"::Billable, true, 50);
        AddRule(Enum::"KVS Time Group Field"::"Source Space", false, 60);
        AddRule(Enum::"KVS Time Group Field"::"Source Folder", false, 70);
        AddRule(Enum::"KVS Time Group Field"::"Source List", false, 80);
        AddRule(Enum::"KVS Time Group Field"::"Source Task", false, 90);
        AddRule(Enum::"KVS Time Group Field"::"Source User", false, 100);
    end;

    local procedure AddRule(GroupField: Enum "KVS Time Group Field"; IncludeInKey: Boolean; Sequence: Integer)
    var
        Rule: Record "KVS Time Grouping Rule";
    begin
        if Rule.Get(GroupField) then
            exit;
        Rule.Init();
        Rule."Group Field" := GroupField;
        Rule."Include in Key" := IncludeInKey;
        Rule.Sequence := Sequence;
        Rule.Insert();
    end;

    local procedure EffectiveDate(TimeEntry: Record "KVS Time Entry"): Date
    begin
        if (Setup."Day Boundary Starts At" <> 0T) and
           (TimeEntry."Start Time" <> 0T) and
           (TimeEntry."Start Time" < Setup."Day Boundary Starts At")
        then
            exit(TimeEntry."Date" - 1);
        exit(TimeEntry."Date");
    end;

    /// <summary>
    /// True when any of the entry's source values is marked Exclude - a folder of
    /// internal work, for instance.
    /// </summary>
    local procedure IsExcluded(TimeEntry: Record "KVS Time Entry"): Boolean
    var
        ValueMapping: Record "KVS Time Source Mapping";
    begin
        exit(ValueMapping.IsExcluded(TimeEntry));
    end;

    local procedure BuildShape(TimeEntry: Record "KVS Time Entry"; EffDate: Date; var Shape: Record "KVS Project Time Jnl. Line")
    begin
        Shape.Init();
        Shape."Entry Type" := TimeEntry."Entry Type";
        Shape."Date" := EffDate;
        Shape.Billable := TimeEntry.Billable;
        Shape."Project No." := ResolveTarget(TimeEntry, Enum::"KVS Source Level Target"::Project, '');
        Shape."Project Task No." := ResolveTarget(TimeEntry, Enum::"KVS Source Level Target"::"Project Task", Shape."Project No.");
        Shape."Work Type Code" :=
            CopyStr(ResolveTarget(TimeEntry, Enum::"KVS Source Level Target"::"Work Type", ''), 1, MaxStrLen(Shape."Work Type Code"));
        Shape."Resource No." := ResolveTarget(TimeEntry, Enum::"KVS Source Level Target"::Resource, '');

        // Work Item is carried through as written, not resolved to a code.
        Shape."Work Item" := RawTarget(TimeEntry, Enum::"KVS Source Level Target"::"Work Item");

        Shape."Customer No." := ResolveTarget(TimeEntry, Enum::"KVS Source Level Target"::Customer, '');
        if Shape."Customer No." = '' then
            Shape."Customer No." := CustomerFromProject(Shape."Project No.");
    end;

    /// <summary>
    /// Finds the level carrying this meaning for the source, then maps its value.
    /// </summary>
    local procedure ResolveTarget(TimeEntry: Record "KVS Time Entry"; Target: Enum "KVS Source Level Target"; ProjectNo: Code[20]): Code[20]
    var
        Resolver: Codeunit "KVS Resolve Time Target";
    begin
        // Mapping row first, then the source value as the code itself.
        exit(Resolver.Resolve(TimeEntry, Target, ProjectNo));
    end;

    local procedure RawTarget(TimeEntry: Record "KVS Time Entry"; Target: Enum "KVS Source Level Target"): Text[100]
    var
        LevelMapping: Record "KVS Source Level Mapping";
    begin
        exit(TimeEntry.LevelValue(LevelMapping.LevelFor(TimeEntry."Source Type", Target)));
    end;

    local procedure BuildKey(TimeEntry: Record "KVS Time Entry"; EffDate: Date) GroupKey: Text
    var
        Rule: Record "KVS Time Grouping Rule";
        Builder: TextBuilder;
    begin
        // Entry type is always part of the key. Grouping a mileage claim in with an
        // afternoon's consultancy is not a level of detail, it is nonsense.
        Builder.Append(Format(TimeEntry."Entry Type", 0, 9));

        Rule.SetCurrentKey(Sequence);
        Rule.SetRange("Include in Key", true);
        if Rule.FindSet() then
            repeat
                Builder.Append('|');
                case Rule."Group Field" of
                    Enum::"KVS Time Group Field"::"Entry Date":
                        Builder.Append(Format(EffDate, 0, 9));
                    Enum::"KVS Time Group Field"::"Source Space":
                        Builder.Append(TimeEntry."Source Space");
                    Enum::"KVS Time Group Field"::"Source Folder":
                        Builder.Append(TimeEntry."Source Folder");
                    Enum::"KVS Time Group Field"::"Source List":
                        Builder.Append(TimeEntry."Source List");
                    Enum::"KVS Time Group Field"::"Source Project Code":
                        Builder.Append(TimeEntry."Source Project Code");
                    Enum::"KVS Time Group Field"::"Source Budget Code":
                        Builder.Append(TimeEntry."Source Budget Code");
                    Enum::"KVS Time Group Field"::"Source Task":
                        Builder.Append(TimeEntry."Source Task");
                    Enum::"KVS Time Group Field"::"Source Category":
                        Builder.Append(TimeEntry."Source Category");
                    Enum::"KVS Time Group Field"::"Source User":
                        Builder.Append(TimeEntry."Source User");
                    Enum::"KVS Time Group Field"::Billable:
                        Builder.Append(Format(TimeEntry.Billable, 0, 9));
                end;
            until Rule.Next() = 0;
        exit(Builder.ToText());
    end;

    local procedure CustomerFromProject(ProjectNo: Code[20]): Code[20]
    var
        Job: Record Job;
    begin
        if ProjectNo = '' then
            exit('');
        if Job.Get(ProjectNo) then
            exit(Job."Bill-to Customer No.");
        exit('');
    end;

    local procedure AddDescription(var Descriptions: Dictionary of [Integer, List of [Text]]; LineNo: Integer; Description: Text)
    var
        DescList: List of [Text];
        Trimmed: Text;
    begin
        Trimmed := DelChr(Description, '<>', ' ');
        if Trimmed = '' then
            exit;
        if not Descriptions.Get(LineNo, DescList) then
            exit;
        if DescList.Contains(Trimmed) then
            exit;
        DescList.Add(Trimmed);
        Descriptions.Set(LineNo, DescList);
    end;

    local procedure JoinDescriptions(var Descriptions: Dictionary of [Integer, List of [Text]]; LineNo: Integer): Text
    var
        DescList: List of [Text];
        Builder: TextBuilder;
        Item: Text;
        Separator: Text;
    begin
        if not Descriptions.Get(LineNo, DescList) then
            exit('');
        Separator := Setup."Description Separator";
        if Separator = '' then
            Separator := '; ';
        foreach Item in DescList do begin
            if Builder.Length() > 0 then
                Builder.Append(Separator);
            Builder.Append(Item);
        end;
        exit(Builder.ToText());
    end;

    local procedure DefaultInvoiceDescription(JnlLine: Record "KVS Project Time Jnl. Line"): Text[250]
    var
        JobTask: Record "Job Task";
    begin
        case Setup."Default Invoice Desc." of
            Enum::"KVS Invoice Desc. Default"::Blank:
                exit('');
            Enum::"KVS Invoice Desc. Default"::"Work Description":
                exit(JnlLine."Work Description");
            Enum::"KVS Invoice Desc. Default"::"Project Task Name":
                if (JnlLine."Project No." <> '') and (JnlLine."Project Task No." <> '') then
                    if JobTask.Get(JnlLine."Project No.", JnlLine."Project Task No.") then
                        exit(CopyStr(JobTask.Description, 1, MaxStrLen(JnlLine."Invoice Description")));
        end;
        exit('');
    end;

    local procedure SetDays(var JnlLine: Record "KVS Project Time Jnl. Line")
    var
        PerDay: Decimal;
    begin
        PerDay := HoursPerDay(JnlLine."Project No.");
        if PerDay <= 0 then
            exit;
        JnlLine."Time Spent (Days)" := Round(JnlLine."Time Spent (Hrs)" / PerDay, 0.01);
        JnlLine."Time To Bill (Days)" := Round(JnlLine."Time To Bill (Hrs)" / PerDay, 0.01);
    end;

    local procedure HoursPerDay(ProjectNo: Code[20]): Decimal
    var
        Job: Record Job;
    begin
        if ProjectNo <> '' then
            if Job.Get(ProjectNo) then
                if Job."KVS Hours per Day" > 0 then
                    exit(Job."KVS Hours per Day");
        exit(Setup."Default Hours per Day");
    end;

    local procedure LastLineNo(BatchName: Code[10]): Integer
    var
        JnlLine: Record "KVS Project Time Jnl. Line";
    begin
        JnlLine.SetRange("Batch Name", BatchName);
        if JnlLine.FindLast() then
            exit(JnlLine."Line No.");
        exit(0);
    end;

    local procedure LoadSetup()
    begin
        if SetupLoaded then
            exit;
        if not Setup.Get() then begin
            Setup.Init();
            Setup.Insert();
        end;
        SetupLoaded := true;
    end;
}
