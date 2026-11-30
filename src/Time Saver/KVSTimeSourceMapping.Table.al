table 70005 "KVS Time Source Mapping"
{
    Caption = 'KVS Time Source Mapping';
    DataClassification = CustomerContent;

    // A row is a combination of source values that together identify one target.
    // Fill only the levels that qualify it; blank means "don't care". The same budget
    // code under two different project codes is two legitimate rows.

    fields
    {
        field(1; "Line No."; Integer)
        {
            Caption = 'Line No.';
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Source Type"; Enum "KVS Time Source Type")
        {
            Caption = 'Source Type';
        }

        // --- what qualifies this row ---
        field(10; "Source Space"; Text[100])
        {
            Caption = 'Source Space';
        }
        field(11; "Source Folder"; Text[100])
        {
            Caption = 'Source Folder';
        }
        field(12; "Source List"; Text[100])
        {
            Caption = 'Source List';

            trigger OnValidate()
            begin
                SetTargetProject();
            end;
        }
        field(13; "Source Budget Code"; Text[100])
        {
            Caption = 'Source Budget Code';
        }
        field(14; "Source Task"; Text[100])
        {
            Caption = 'Source Task';
        }
        field(15; "Source Category"; Text[100])
        {
            Caption = 'Source Category';
        }
        field(16; "Source User"; Text[100])
        {
            Caption = 'Source User';
        }
        field(17; "Source Project Code"; Text[100])
        {
            Caption = 'Source Project Code';

            trigger OnValidate()
            begin
                SetTargetProject();
            end;
        }

        // --- what it resolves to ---
        field(20; "Target Type"; Enum "KVS Source Level Target")
        {
            Caption = 'Target Type';

            trigger OnValidate()
            begin
                if "Target Type" <> xRec."Target Type" then begin
                    "Target Value" := '';
                    Description := '';
                end;
                SetTargetProject();
            end;
        }
        field(21; "Target Project No."; Code[20])
        {
            Caption = 'Target Project No.';
            Editable = false;
            TableRelation = Job;
            // Derived, not typed: the project this row's own Source Project Code (or,
            // failing that, Source List) resolves to.
            // It exists so the Project Task lookup can filter to the right project -
            // a TableRelation can only read fields of its own record.
        }
        field(22; "Target Value"; Code[20])
        {
            Caption = 'Target Value';
            TableRelation =
                if ("Target Type" = const(Customer)) Customer
                else
                if ("Target Type" = const(Project)) Job
                else
                if ("Target Type" = const("Work Type")) "Work Type"
                else
                if ("Target Type" = const(Resource)) Resource
                else
                if ("Target Type" = const("Project Task")) "Job Task"."Job Task No."
                    where("Job No." = field("Target Project No."));

            trigger OnValidate()
            begin
                Description := TargetDescription();
            end;
        }
        field(23; Description; Text[100])
        {
            Caption = 'Description';
            // The name of the record picked, filled on validate. Two projects can both
            // use BC-001 and call it different things, which is what makes this useful.
        }
        field(24; Exclude; Boolean)
        {
            Caption = 'Exclude';
            // Entries matching this row are not processed at all. This is how a folder
            // of internal work stays out of the journal.
        }
    }

    keys
    {
        key(PK; "Line No.")
        {
            Clustered = true;
        }
        key(Matching; "Source Type", "Target Type")
        {
        }
        key(Excludes; "Source Type", Exclude)
        {
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Target Value", Description)
        {
        }
    }

    /// <summary>
    /// The best-matching row for this entry and target, or false if none matches.
    /// Every filled-in column must match; the row matching most columns wins.
    /// </summary>
    procedure Resolve(TimeEntry: Record "KVS Time Entry"; TargetType: Enum "KVS Source Level Target"; var Matched: Record "KVS Time Source Mapping"): Boolean
    var
        Candidate: Record "KVS Time Source Mapping";
        BestScore: Integer;
        Score: Integer;
    begin
        BestScore := -1;
        Candidate.SetRange("Source Type", TimeEntry."Source Type");
        Candidate.SetRange("Target Type", TargetType);
        if Candidate.FindSet() then
            repeat
                Score := MatchScore(Candidate, TimeEntry);
                if Score > BestScore then begin
                    BestScore := Score;
                    Matched := Candidate;
                end;
            until Candidate.Next() = 0;
        exit(BestScore >= 0);
    end;

    /// <summary>
    /// True when any row marked Exclude matches this entry.
    /// </summary>
    procedure IsExcluded(TimeEntry: Record "KVS Time Entry"): Boolean
    var
        Candidate: Record "KVS Time Source Mapping";
    begin
        Candidate.SetRange("Source Type", TimeEntry."Source Type");
        Candidate.SetRange(Exclude, true);
        if Candidate.FindSet() then
            repeat
                if MatchScore(Candidate, TimeEntry) >= 0 then
                    exit(true);
            until Candidate.Next() = 0;
        exit(false);
    end;

    /// <summary>
    /// -1 when a filled-in column disagrees with the entry, otherwise how many
    /// filled-in columns matched. A row with nothing filled in scores 0 and acts as
    /// a catch-all.
    /// </summary>
    local procedure MatchScore(Candidate: Record "KVS Time Source Mapping"; TimeEntry: Record "KVS Time Entry") Score: Integer
    begin
        if not Agrees(Candidate."Source Space", TimeEntry."Source Space", Score) then
            exit(-1);
        if not Agrees(Candidate."Source Folder", TimeEntry."Source Folder", Score) then
            exit(-1);
        if not Agrees(Candidate."Source List", TimeEntry."Source List", Score) then
            exit(-1);
        if not Agrees(Candidate."Source Project Code", TimeEntry."Source Project Code", Score) then
            exit(-1);
        if not Agrees(Candidate."Source Budget Code", TimeEntry."Source Budget Code", Score) then
            exit(-1);
        if not Agrees(Candidate."Source Task", TimeEntry."Source Task", Score) then
            exit(-1);
        if not Agrees(Candidate."Source Category", TimeEntry."Source Category", Score) then
            exit(-1);
        if not Agrees(Candidate."Source User", TimeEntry."Source User", Score) then
            exit(-1);
    end;

    local procedure Agrees(RowValue: Text[100]; EntryValue: Text[100]; var Score: Integer): Boolean
    begin
        if RowValue = '' then
            exit(true);
        if RowValue <> EntryValue then
            exit(false);
        Score += 1;
        exit(true);
    end;

    /// <summary>
    /// The project this row's own Source Project Code resolves to - or its Source
    /// List, for sources without a project code - so the task lookup can filter to it.
    /// </summary>
    local procedure SetTargetProject()
    var
        ProjectRow: Record "KVS Time Source Mapping";
    begin
        "Target Project No." := '';
        if ("Source Project Code" = '') and ("Source List" = '') then
            exit;
        ProjectRow.SetRange("Source Type", "Source Type");
        ProjectRow.SetRange("Target Type", Enum::"KVS Source Level Target"::Project);
        if "Source Project Code" <> '' then
            ProjectRow.SetRange("Source Project Code", "Source Project Code")
        else
            ProjectRow.SetRange("Source List", "Source List");
        if ProjectRow.FindFirst() then
            "Target Project No." := ProjectRow."Target Value";
    end;

    local procedure TargetDescription(): Text[100]
    var
        Customer: Record Customer;
        Job: Record Job;
        JobTask: Record "Job Task";
        WorkType: Record "Work Type";
        Resource: Record Resource;
    begin
        if "Target Value" = '' then
            exit('');
        case "Target Type" of
            Enum::"KVS Source Level Target"::Customer:
                if Customer.Get("Target Value") then
                    exit(CopyStr(Customer.Name, 1, 100));
            Enum::"KVS Source Level Target"::Project:
                if Job.Get("Target Value") then
                    exit(CopyStr(Job.Description, 1, 100));
            Enum::"KVS Source Level Target"::"Project Task":
                if JobTask.Get("Target Project No.", "Target Value") then
                    exit(CopyStr(JobTask.Description, 1, 100));
            Enum::"KVS Source Level Target"::"Work Type":
                if WorkType.Get("Target Value") then
                    exit(CopyStr(WorkType.Description, 1, 100));
            Enum::"KVS Source Level Target"::Resource:
                if Resource.Get("Target Value") then
                    exit(CopyStr(Resource.Name, 1, 100));
        end;
        exit('');
    end;
}
