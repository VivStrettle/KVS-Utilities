table 70002 "KVS Project Time Entry"
{
    Caption = 'KVS Project Time Entry';
    DataClassification = CustomerContent;
    LookupPageId = "KVS Project Time Entries";
    DrillDownPageId = "KVS Project Time Entries";

    // Posted. Every output reads this table. Numbers are fixed at posting; the
    // presentation fields stay editable so a line can be re-worded for a later
    // destination without a reversal.

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
        }

        field(2; "Entry Type"; Enum "KVS Entry Type")
        {
            Caption = 'Entry Type';
            Editable = false;
        }

        field(10; "Resource No."; Code[20])
        {
            Caption = 'Resource No.';
            TableRelation = Resource;
            Editable = false;
        }
        field(11; "Date"; Date)
        {
            Caption = 'Date';
            Editable = false;
        }
        field(12; "Week Start Date"; Date)
        {
            Caption = 'Week Start Date';
            Editable = false;
        }
        field(13; "Week No."; Integer)
        {
            Caption = 'Week No.';
            Editable = false;
        }

        field(20; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
            Editable = false;
        }
        field(21; "Project No."; Code[20])
        {
            Caption = 'Project No.';
            TableRelation = Job;
            Editable = false;
        }
        field(22; "Project Task No."; Code[20])
        {
            Caption = 'Project Task No.';
            TableRelation = "Job Task"."Job Task No." where("Job No." = field("Project No."));
            Editable = false;
        }
        field(23; "Work Type Code"; Code[10])
        {
            Caption = 'Work Type Code';
            TableRelation = "Work Type";
            Editable = false;
        }
        field(24; "Work Item"; Text[100])
        {
            Caption = 'Work Item';
            Editable = false;
        }
        field(25; "Task Type"; Code[20])
        {
            Caption = 'Task Type';
            Editable = false;
        }
        field(26; "Project Stage"; Code[20])
        {
            Caption = 'Project Stage';
            Editable = false;
        }

        field(30; "Time Spent (Mins)"; Integer)
        {
            Caption = 'Time Spent (Mins)';
            Editable = false;
        }
        field(31; "Time Spent (Hrs)"; Decimal)
        {
            Caption = 'Time Spent (Hrs)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(32; "Time Spent (Days)"; Decimal)
        {
            Caption = 'Time Spent (Days)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(33; "Time To Bill (Mins)"; Integer)
        {
            Caption = 'Time To Bill (Mins)';
            Editable = false;
        }
        field(34; "Time To Bill (Hrs)"; Decimal)
        {
            Caption = 'Time To Bill (Hrs)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(35; "Time To Bill (Days)"; Decimal)
        {
            Caption = 'Time To Bill (Days)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }

        field(40; Billable; Boolean)
        {
            Caption = 'Billable';
            Editable = false;
        }
        field(41; "Work Description"; Text[250])
        {
            Caption = 'Work Description';
        }
        field(42; "Invoice Description"; Text[250])
        {
            Caption = 'Invoice Description';
        }
        field(43; "Earliest Start Time"; Time)
        {
            Caption = 'Earliest Start Time';
            Editable = false;
        }

        field(50; "Posted On"; DateTime)
        {
            Caption = 'Posted On';
            Editable = false;
        }
        field(51; "Posted By"; Code[50])
        {
            Caption = 'Posted By';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
            Editable = false;
        }
        field(52; "Source Batch Name"; Code[10])
        {
            Caption = 'Source Batch Name';
            Editable = false;
            // Which journal batch this came out of. Informational only.
        }

        field(54; "Register No."; Integer)
        {
            Caption = 'Register No.';
            TableRelation = "KVS Project Time Register";
            Editable = false;
            // The posting run that created this entry.
        }
        field(53; "Source Entry Count"; Integer)
        {
            Caption = 'Source Entry Count';
            FieldClass = FlowField;
            // The imported time entries this posted entry was made from.
            CalcFormula = count("KVS Time Entry" where("Project Time Entry No." = field("Entry No.")));
            Editable = false;
        }

        field(60; "FreeAgent Timeslip ID"; Text[50])
        {
            Caption = 'FreeAgent Timeslip ID';
            Editable = false;
        }
        field(61; "FreeAgent Sent On"; DateTime)
        {
            Caption = 'FreeAgent Sent On';
            Editable = false;
        }
        field(68; "FreeAgent Last Error"; Text[250])
        {
            Caption = 'FreeAgent Last Error';
            Editable = false;
            // What the push tool reported when the last attempt did not succeed.
            // Cleared when a send succeeds.
        }
        field(62; "Smartsheet Row ID"; Text[50])
        {
            Caption = 'Smartsheet Row ID';
            Editable = false;
        }
        field(63; "Smartsheet Sent On"; DateTime)
        {
            Caption = 'Smartsheet Sent On';
            Editable = false;
        }
        field(64; "Jira Issue Key"; Text[50])
        {
            Caption = 'Jira Issue Key';
            Editable = false;
            // The issue the entry was actually exported to - copied from the project
            // task's External Task No. at export, so it stays true if that changes.
        }
        field(65; "Jira Worklog ID"; Text[50])
        {
            Caption = 'Jira Worklog ID';
            Editable = false;
        }
        field(66; "Jira Sent On"; DateTime)
        {
            Caption = 'Jira Sent On';
            Editable = false;
        }
        field(69; "Jira Last Error"; Text[250])
        {
            Caption = 'Jira Last Error';
            Editable = false;
            // What Jira said when the last send did not succeed. Cleared on success.
        }
        field(67; "Transferred to Proj. Journal"; Boolean)
        {
            Caption = 'Transferred to Proj. Journal';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Sorting; "Date", "Project No.", "Project Task No.")
        {
        }
        key(Project; "Project No.", "Date")
        {
        }
        key(WeekView; "Resource No.", "Week Start Date")
        {
        }
        key(Register; "Register No.")
        {
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Date", "Project No.", "Work Item", "Invoice Description")
        {
        }
    }

    procedure TimeSpentHHMM(): Text
    begin
        exit(MinutesToHHMM("Time Spent (Mins)"));
    end;

    procedure TimeToBillHHMM(): Text
    begin
        exit(MinutesToHHMM("Time To Bill (Mins)"));
    end;

    local procedure MinutesToHHMM(Minutes: Integer): Text
    var
        MinutesPart: Text;
    begin
        MinutesPart := Format(Minutes mod 60);
        if StrLen(MinutesPart) = 1 then
            MinutesPart := '0' + MinutesPart;
        exit(StrSubstNo(HHMMTok, Minutes div 60, MinutesPart));
    end;

    var
        HHMMTok: Label '%1:%2', Comment = '%1 = whole hours, %2 = remaining minutes', Locked = true;
}
