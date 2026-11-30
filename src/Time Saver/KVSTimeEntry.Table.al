table 70000 "KVS Time Entry"
{
    Caption = 'KVS Time Entry';
    DataClassification = CustomerContent;
    LookupPageId = "KVS Time Entries";
    DrillDownPageId = "KVS Time Entries";

    // Source data, kept as the source wrote it and never edited by hand. This is the
    // drill-down behind every journal line and posted entry, so it is permanent.
    // Re-import matches on Source Type + Source Entry ID.

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Source Type"; Enum "KVS Time Source Type")
        {
            Caption = 'Source Type';
        }
        field(3; "Source Entry ID"; Text[50])
        {
            Caption = 'Source Entry ID';
            // The source system's identifier for this entry, not for its task.
        }
        field(4; "Entry Type"; Enum "KVS Entry Type")
        {
            Caption = 'Entry Type';
        }

        // --- the source's own containers, named as the source names them ---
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
        }
        field(13; "Source Budget Code"; Text[100])
        {
            Caption = 'Source Budget Code';
            // The budget the time is booked against. Not unique on its own - BC-001
            // can mean different things on two projects - so group with the project.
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
        }
        field(18; "Source Budget Name"; Text[100])
        {
            Caption = 'Source Budget Name';
            // Descriptive only - used as the task description when a missing project
            // task is created from the time entries.
        }

        // --- the measurement, which needs no mapping ---
        field(20; Description; Text[250])
        {
            Caption = 'Description';
        }
        field(21; "Date"; Date)
        {
            Caption = 'Date';
        }
        field(22; "Start Time"; Time)
        {
            Caption = 'Start Time';
        }
        field(23; "End Time"; Time)
        {
            Caption = 'End Time';
        }
        field(24; "Duration (Hrs)"; Decimal)
        {
            Caption = 'Duration (Hrs)';
            DecimalPlaces = 0 : 2;
            MinValue = 0;
        }
        field(25; "Duration (Mins)"; Integer)
        {
            Caption = 'Duration (Mins)';
            MinValue = 0;
            // Both arrive from the source. Whichever is missing is calculated from the
            // other on import. Minutes are what totals are summed on, so grouped lines
            // never accumulate rounding from the decimal.
        }
        field(26; Billable; Boolean)
        {
            Caption = 'Billable';
        }

        // --- where this entry has got to ---
        field(40; "Jnl. Batch Name"; Code[10])
        {
            Caption = 'Jnl. Batch Name';
            Editable = false;
            TableRelation = "KVS Project Time Jnl. Batch";
        }
        field(41; "Jnl. Line No."; Integer)
        {
            Caption = 'Jnl. Line No.';
            Editable = false;
            TableRelation = "KVS Project Time Jnl. Line"."Line No."
                where("Batch Name" = field("Jnl. Batch Name"));
        }
        field(42; "Project Time Entry No."; Integer)
        {
            Caption = 'Project Time Entry No.';
            Editable = false;
            TableRelation = "KVS Project Time Entry"."Entry No.";
        }
        field(43; Closed; Boolean)
        {
            Caption = 'Closed';
            Editable = false;
            // Needs no further processing. Project Time Entry No. says why: filled in
            // means posted, blank means closed off deliberately.
        }

        // --- import housekeeping ---
        field(50; "Imported On"; DateTime)
        {
            Caption = 'Imported On';
            Editable = false;
        }
        field(51; "Import Batch ID"; Guid)
        {
            Caption = 'Import Batch ID';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(SourceRef; "Source Type", "Source Entry ID")
        {
        }
        key(Journal; "Jnl. Batch Name", "Jnl. Line No.")
        {
        }
        key(Processing; Closed, "Jnl. Batch Name", "Entry Type", "Date")
        {
        }
        key(PostedEntry; "Project Time Entry No.")
        {
        }
        key(ImportBatch; "Import Batch ID")
        {
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Date", "Source Task", "Duration (Hrs)", Description)
        {
        }
    }

    /// <summary>
    /// Fills in whichever of the two durations was not supplied.
    /// </summary>
    procedure BalanceDuration()
    begin
        if ("Duration (Mins)" = 0) and ("Duration (Hrs)" <> 0) then
            "Duration (Mins)" := Round("Duration (Hrs)" * 60, 1);
        if ("Duration (Hrs)" = 0) and ("Duration (Mins)" <> 0) then
            "Duration (Hrs)" := Round("Duration (Mins)" / 60, 0.01);
    end;

    /// <summary>
    /// Clears the journal link on open entries whose journal line no longer exists -
    /// lines deleted before deleting a line released its entries. Returns how many.
    /// </summary>
    procedure ReleaseOrphans() Released: Integer
    var
        TimeEntry: Record "KVS Time Entry";
        Orphan: Record "KVS Time Entry";
        JnlLine: Record "KVS Project Time Jnl. Line";
    begin
        TimeEntry.SetRange(Closed, false);
        TimeEntry.SetFilter("Jnl. Line No.", '<>0');
        if TimeEntry.FindSet() then
            repeat
                if not JnlLine.Get(TimeEntry."Jnl. Batch Name", TimeEntry."Jnl. Line No.") then begin
                    Orphan := TimeEntry;
                    Orphan."Jnl. Batch Name" := '';
                    Orphan."Jnl. Line No." := 0;
                    Orphan.Modify();
                    Released += 1;
                end;
            until TimeEntry.Next() = 0;
    end;

    /// <summary>
    /// True while the entry can still be refreshed from the source: not yet grouped
    /// into a journal line and not closed. Once grouped, the journal line was built
    /// from it and may have been edited by hand, so the source no longer wins.
    /// </summary>
    procedure CanRefreshFromSource(): Boolean
    begin
        exit(("Jnl. Line No." = 0) and not Closed);
    end;

    /// <summary>
    /// Copies everything the source owns from Incoming. Used by the API and the Excel
    /// import so both refresh an entry in exactly the same way.
    /// </summary>
    procedure TransferSourceFields(Incoming: Record "KVS Time Entry")
    begin
        "Entry Type" := Incoming."Entry Type";
        "Date" := Incoming."Date";
        "Start Time" := Incoming."Start Time";
        "End Time" := Incoming."End Time";
        "Duration (Hrs)" := Incoming."Duration (Hrs)";
        "Duration (Mins)" := Incoming."Duration (Mins)";
        BalanceDuration();
        Description := Incoming.Description;
        "Source Space" := Incoming."Source Space";
        "Source Folder" := Incoming."Source Folder";
        "Source List" := Incoming."Source List";
        "Source Task" := Incoming."Source Task";
        "Source Category" := Incoming."Source Category";
        "Source Project Code" := Incoming."Source Project Code";
        "Source Budget Code" := Incoming."Source Budget Code";
        "Source Budget Name" := Incoming."Source Budget Name";
        Billable := Incoming.Billable;
        "Source User" := Incoming."Source User";
        "Import Batch ID" := Incoming."Import Batch ID";
    end;

    /// <summary>
    /// The value at a given source level, for the mapping and the grouping key.
    /// </summary>
    procedure LevelValue(Level: Enum "KVS Source Level"): Text[100]
    begin
        case Level of
            Enum::"KVS Source Level"::Space:
                exit("Source Space");
            Enum::"KVS Source Level"::Folder:
                exit("Source Folder");
            Enum::"KVS Source Level"::List:
                exit("Source List");
            Enum::"KVS Source Level"::"Budget Code":
                exit("Source Budget Code");
            Enum::"KVS Source Level"::"Project Code":
                exit("Source Project Code");
            Enum::"KVS Source Level"::Task:
                exit("Source Task");
            Enum::"KVS Source Level"::Category:
                exit("Source Category");
            Enum::"KVS Source Level"::"User":
                exit("Source User");
        end;
        exit('');
    end;
}
