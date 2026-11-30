table 70006 "KVS Project Time Jnl. Batch"
{
    Caption = 'KVS Project Time Jnl. Batch';
    DataClassification = CustomerContent;
    LookupPageId = "KVS Project Time Jnl. Batches";
    DrillDownPageId = "KVS Project Time Jnl. Batches";

    // No template table. Standard BC has templates because the general journal serves
    // many purposes; this journal serves one.

    fields
    {
        field(1; Name; Code[10])
        {
            Caption = 'Name';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "No. of Lines"; Integer)
        {
            Caption = 'No. of Lines';
            FieldClass = FlowField;
            CalcFormula = count("KVS Project Time Jnl. Line" where("Batch Name" = field(Name)));
            Editable = false;
        }
        field(4; "Total Hrs to Bill"; Decimal)
        {
            Caption = 'Total Hrs to Bill';
            FieldClass = FlowField;
            CalcFormula = sum("KVS Project Time Jnl. Line"."Time To Bill (Hrs)" where("Batch Name" = field(Name)));
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(5; "Total Hrs Spent"; Decimal)
        {
            Caption = 'Total Hrs Spent';
            FieldClass = FlowField;
            CalcFormula = sum("KVS Project Time Jnl. Line"."Time Spent (Hrs)" where("Batch Name" = field(Name)));
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
    }

    keys
    {
        key(PK; Name)
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; Name, Description)
        {
        }
    }

    trigger OnDelete()
    var
        JnlLine: Record "KVS Project Time Jnl. Line";
    begin
        JnlLine.SetRange("Batch Name", Name);
        if not JnlLine.IsEmpty() then
            Error(HasLinesErr, Name);
    end;

    /// <summary>
    /// Returns a batch to work in, creating the default one the first time.
    /// </summary>
    procedure GetDefault(): Code[10]
    var
        Batch: Record "KVS Project Time Jnl. Batch";
    begin
        if Batch.FindFirst() then
            exit(Batch.Name);
        Batch.Init();
        Batch.Name := DefaultNameTok;
        Batch.Description := DefaultDescriptionTxt;
        Batch.Insert();
        exit(Batch.Name);
    end;

    var
        HasLinesErr: Label 'Batch %1 still has journal lines. Post or delete them first.', Comment = '%1 = batch name';
        DefaultNameTok: Label 'DEFAULT', Locked = true;
        DefaultDescriptionTxt: Label 'Default batch';
}
