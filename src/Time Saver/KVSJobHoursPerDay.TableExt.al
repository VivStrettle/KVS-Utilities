tableextension 70000 "KVS Job Hours per Day" extends Job
{
    fields
    {
        field(70000; "KVS Hours per Day"; Decimal)
        {
            Caption = 'Hours per Day';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            ToolTip = 'Specifies how many hours count as one day when time on this project is converted to days. Leave blank to use the default in Time Saver Setup.';
        }
        field(70002; "KVS External System Code"; Code[20])
        {
            Caption = 'External System';
            DataClassification = CustomerContent;
            TableRelation = "KVS External System";
            ToolTip = 'Specifies the client-facing system this project''s time is sent to, such as the client''s Jira or Smartsheet. FreeAgent billing is separate and applies to every project.';
        }
        field(70001; "KVS External Project Code"; Text[50])
        {
            Caption = 'External Project Code';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies what this project is called in the external system time is sent to, such as the Jira project key.';
        }
    }
}
