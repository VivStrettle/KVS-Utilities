tableextension 70001 "KVS Job Task External" extends "Job Task"
{
    fields
    {
        field(70000; "KVS External Task No."; Text[50])
        {
            Caption = 'External Task No.';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies what this project task is called in the external system time is sent to, such as the Jira issue key.';
        }
    }
}
