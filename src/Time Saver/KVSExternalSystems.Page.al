page 70212 "KVS External Systems"
{
    Caption = 'External Systems';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "KVS External System";

    layout
    {
        area(Content)
        {
            repeater(Systems)
            {
                field("Code"; Rec."Code")
                {
                    ToolTip = 'Specifies the code projects use to point at this connection, such as AMC-SMARTSHEET or DNATA-JIRA.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what this connection is.';
                }
                field("System Type"; Rec."System Type")
                {
                    ToolTip = 'Specifies the kind of system, which decides how time is sent to it.';
                }
                field("Used For"; Rec."Used For")
                {
                    ToolTip = 'Specifies whether time comes from this system, goes to it, or both.';
                }
                field("Base URL"; Rec."Base URL")
                {
                    ToolTip = 'Specifies the address of the site, such as https://yourcompany.atlassian.net.';
                }
                field("Target ID"; Rec."Target ID")
                {
                    ToolTip = 'Specifies where in the system time is sent - for Smartsheet, the ID of the sheet for this client (File > Properties in Smartsheet). Leave blank for Jira.';
                }
                field("User Name"; Rec."User Name")
                {
                    ToolTip = 'Specifies the non-secret part of the login, such as a user e-mail or client ID.';
                }
                field(SecretStatus; SecretStatusText)
                {
                    Caption = 'Secret';
                    Editable = false;
                    ToolTip = 'Specifies whether a password, token or client secret has been stored. The value itself is never shown.';
                }
                field(Enabled; Rec.Enabled)
                {
                    ToolTip = 'Specifies whether this connection is in use.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(Users)
            {
                Caption = 'Users';
                Image = Users;
                RunObject = page "KVS External System Users";
                RunPageLink = "External System Code" = field("Code");
                ToolTip = 'Opens who each resource is in this system, such as their login e-mail on a client''s Jira.';
            }
        }
        area(Processing)
        {
            action(SetSecret)
            {
                Caption = 'Set Secret';
                Image = EncryptionKeys;
                ToolTip = 'Stores the password, API token or client secret for this connection. It is kept in isolated storage, never in the table, and cannot be read back on screen.';

                trigger OnAction()
                var
                    SecretDialog: Page "KVS External System Secret";
                begin
                    if SecretDialog.RunModal() = Action::OK then
                        if SecretDialog.HasValue() then
                            Rec.SetSecret(SecretDialog.GetValue());
                    CurrPage.Update(false);
                end;
            }
            action(ClearSecret)
            {
                Caption = 'Clear Secret';
                Image = Delete;
                ToolTip = 'Removes the stored secret for this connection.';

                trigger OnAction()
                begin
                    if Confirm(ClearQst, false, Rec."Code") then
                        Rec.ClearSecret();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec.HasSecret() then
            SecretStatusText := SetTxt
        else
            SecretStatusText := NotSetTxt;
    end;

    var
        SecretStatusText: Text;
        SetTxt: Label 'Set';
        NotSetTxt: Label 'Not set';
        ClearQst: Label 'Remove the stored secret for %1?', Comment = '%1 = system code';
}
