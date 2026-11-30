table 70009 "KVS External System"
{
    Caption = 'KVS External System';
    DataClassification = CustomerContent;
    LookupPageId = "KVS External Systems";
    DrillDownPageId = "KVS External Systems";

    // One row per connection: two clients' Jira sites are two rows. The secret is
    // never held in a field - it lives in IsolatedStorage, keyed to this record.

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "System Type"; Enum "KVS External System Type")
        {
            Caption = 'System Type';
        }
        field(4; "Used For"; Enum "KVS External System Use")
        {
            Caption = 'Used For';
        }
        field(5; "Base URL"; Text[250])
        {
            Caption = 'Base URL';
            ExtendedDatatype = URL;
        }
        field(6; "User Name"; Text[250])
        {
            Caption = 'User Name';
            DataClassification = EndUserIdentifiableInformation;
            // The non-secret half of the login: a user e-mail, a client ID.
        }
        field(8; "Target ID"; Text[100])
        {
            Caption = 'Target ID';
            // Where in the system time goes, when the site alone does not say: for
            // Smartsheet, the sheet ID. Blank for Jira - issue keys do that job.
        }
        field(7; Enabled; Boolean)
        {
            Caption = 'Enabled';
            InitValue = true;
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Code", Description, "System Type")
        {
        }
    }

    trigger OnDelete()
    begin
        ClearSecret();
    end;

    procedure SetSecret(Secret: SecretText)
    begin
        IsolatedStorage.Set(SecretKey(), Secret, DataScope::Company);
    end;

    procedure GetSecret(var Secret: SecretText): Boolean
    begin
        if not HasSecret() then
            exit(false);
        IsolatedStorage.Get(SecretKey(), DataScope::Company, Secret);
        exit(true);
    end;

    procedure HasSecret(): Boolean
    begin
        exit(IsolatedStorage.Contains(SecretKey(), DataScope::Company));
    end;

    procedure ClearSecret()
    begin
        if HasSecret() then
            IsolatedStorage.Delete(SecretKey(), DataScope::Company);
    end;

    local procedure SecretKey(): Text
    begin
        // SystemId rather than Code, so renaming the code keeps the secret.
        exit('KVS-EXTSYS-' + Format(SystemId, 0, 4));
    end;
}
