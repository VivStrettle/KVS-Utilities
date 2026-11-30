table 70008 "KVS Time Saver Cue"
{
    Caption = 'KVS Time Saver Cue';
    DataClassification = CustomerContent;

    // One record, only there to carry the FlowFields behind the Activities cues.

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(10; "Open Time Entries"; Integer)
        {
            Caption = 'Time Entries - Open';
            FieldClass = FlowField;
            // Not yet in a journal and not closed.
            CalcFormula = count("KVS Time Entry" where(Closed = const(false),
                                                       "Jnl. Line No." = const(0)));
            Editable = false;
        }
        field(11; "Time Jnl. Lines"; Integer)
        {
            Caption = 'Time Journal Lines';
            FieldClass = FlowField;
            CalcFormula = count("KVS Project Time Jnl. Line");
            Editable = false;
        }
        field(12; "Hrs Waiting to Post"; Decimal)
        {
            Caption = 'Time Waiting to Post (Hrs)';
            FieldClass = FlowField;
            CalcFormula = sum("KVS Project Time Jnl. Line"."Time Spent (Hrs)");
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(14; "Days to Bill Waiting"; Decimal)
        {
            Caption = 'Time to Bill (Days)';
            FieldClass = FlowField;
            // Journal lines not yet posted, in days.
            CalcFormula = sum("KVS Project Time Jnl. Line"."Time To Bill (Days)");
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(13; "Posted Hrs to Bill"; Decimal)
        {
            Caption = 'Posted - Ready to Process (Hrs to Bill)';
            FieldClass = FlowField;
            // Every posted entry for now, until "finished" is defined.
            CalcFormula = sum("KVS Project Time Entry"."Time To Bill (Hrs)");
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
