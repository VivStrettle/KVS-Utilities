enum 70110 "KVS External System Type"
{
    Caption = 'External System Type';
    Extensible = true;

    // The kind of system - what the code does differently. The connections
    // themselves (which Jira site, which login) are rows in KVS External System.

    value(0; " ")
    {
        Caption = ' ';
    }
    value(1; ClickUp)
    {
        Caption = 'ClickUp';
    }
    value(2; FreeAgent)
    {
        Caption = 'FreeAgent';
    }
    value(3; Jira)
    {
        Caption = 'Jira';
    }
    value(4; Smartsheet)
    {
        Caption = 'Smartsheet';
    }
}
