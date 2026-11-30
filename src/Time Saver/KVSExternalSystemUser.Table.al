table 70010 "KVS External System User"
{
    Caption = 'KVS External System User';
    DataClassification = CustomerContent;
    LookupPageId = "KVS External System Users";
    DrillDownPageId = "KVS External System Users";

    // Who a resource is in a given system. The same person is a different login on
    // each client's Jira - viv@enhance... on one, something else on the next.

    fields
    {
        field(1; "External System Code"; Code[20])
        {
            Caption = 'External System Code';
            TableRelation = "KVS External System";
            NotBlank = true;
        }
        field(2; "Resource No."; Code[20])
        {
            Caption = 'Resource No.';
            TableRelation = Resource;
            NotBlank = true;
        }
        field(3; "External User ID"; Text[250])
        {
            Caption = 'External User ID';
            DataClassification = EndUserIdentifiableInformation;
            // For Jira, the e-mail the person logs in with on that site - the
            // Worklog Author.
        }
        field(4; "Resource Name"; Text[100])
        {
            Caption = 'Resource Name';
            FieldClass = FlowField;
            CalcFormula = lookup(Resource.Name where("No." = field("Resource No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "External System Code", "Resource No.")
        {
            Clustered = true;
        }
    }
}
