page 70214 "KVS External System Users"
{
    Caption = 'External System Users';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "KVS External System User";

    layout
    {
        area(Content)
        {
            repeater(Users)
            {
                field("External System Code"; Rec."External System Code")
                {
                    ToolTip = 'Specifies the connection this login belongs to.';
                }
                field("Resource No."; Rec."Resource No.")
                {
                    ToolTip = 'Specifies the resource.';
                }
                field("Resource Name"; Rec."Resource Name")
                {
                    ToolTip = 'Specifies the resource name.';
                }
                field("External User ID"; Rec."External User ID")
                {
                    ToolTip = 'Specifies who this resource is in that system - for Jira, the e-mail address they log in with on that site, used as the worklog author.';
                }
            }
        }
    }
}
