table 70011 "KVS Project Time Register"
{
    Caption = 'KVS Project Time Register';
    DataClassification = CustomerContent;
    LookupPageId = "KVS Project Time Registers";
    DrillDownPageId = "KVS Project Time Registers";

    // One line per posting run of the Project Time Journal: what was posted, from
    // which batch, by whom and when. Batch names are reused week after week, so the
    // register - not the batch - is what identifies a run.

    fields
    {
        field(1; "No."; Integer)
        {
            Caption = 'No.';
            Editable = false;
        }
        field(2; "From Entry No."; Integer)
        {
            Caption = 'From Entry No.';
            TableRelation = "KVS Project Time Entry";
            Editable = false;
        }
        field(3; "To Entry No."; Integer)
        {
            Caption = 'To Entry No.';
            TableRelation = "KVS Project Time Entry";
            Editable = false;
        }
        field(4; "Batch Name"; Code[10])
        {
            Caption = 'Batch Name';
            Editable = false;
        }
        field(5; "No. of Entries"; Integer)
        {
            Caption = 'No. of Entries';
            Editable = false;
        }
        field(6; "Total Hrs Spent"; Decimal)
        {
            Caption = 'Total Hrs Spent';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(7; "Total Hrs to Bill"; Decimal)
        {
            Caption = 'Total Hrs to Bill';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(8; "Posted On"; DateTime)
        {
            Caption = 'Posted On';
            Editable = false;
        }
        field(9; "Posted By"; Code[50])
        {
            Caption = 'Posted By';
            TableRelation = User."User Name";
            ValidateTableRelation = false;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}
