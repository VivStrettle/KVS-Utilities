page 70213 "KVS External System Secret"
{
    Caption = 'Set Secret';
    PageType = StandardDialog;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(SecretField; SecretValue)
            {
                Caption = 'Secret';
                ExtendedDatatype = Masked;
                ToolTip = 'Specifies the password, API token or client secret. It is stored securely and never shown again.';
            }
        }
    }

    procedure HasValue(): Boolean
    begin
        exit(SecretValue <> '');
    end;

    procedure GetValue(): SecretText
    var
        Secret: SecretText;
    begin
        Secret := SecretValue;
        exit(Secret);
    end;

    var
        [NonDebuggable]
        SecretValue: Text;
}
