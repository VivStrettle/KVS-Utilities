page 70202 "KVS Time Saver Setup"
{
    Caption = 'Time Saver Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "KVS Time Saver Setup";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Calendar)
            {
                Caption = 'Calendar';

                field("Week Start Day"; Rec."Week Start Day")
                {
                    ToolTip = 'Specifies which day a week starts on. Week Start Date on every journal line follows this.';
                }
                field("Week No. Convention"; Rec."Week No. Convention")
                {
                    ToolTip = 'Specifies how week numbers are worked out. ISO 8601 numbers weeks from the week containing 4 January.';
                }
                field("Day Boundary Starts At"; Rec."Day Boundary Starts At")
                {
                    ToolTip = 'Specifies when a working day starts. Work before this time counts towards the previous day. Leave blank for midnight.';
                }
            }
            group(Defaults)
            {
                Caption = 'Defaults';

                field("Default Hours per Day"; Rec."Default Hours per Day")
                {
                    ToolTip = 'Specifies how many hours count as one day. Hours per Day on the project takes precedence where it is filled in.';
                }
                field("Default Invoice Desc."; Rec."Default Invoice Desc.")
                {
                    ToolTip = 'Specifies what the invoice description starts as on a new journal line. Blank makes an unfilled one obvious.';
                }
                field("Description Separator"; Rec."Description Separator")
                {
                    ToolTip = 'Specifies what goes between descriptions when several source entries are combined onto one line.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertDefaultRules)
            {
                Caption = 'Insert Default Grouping Rules';
                Image = Default;
                ToolTip = 'Adds the standard grouping rules. Rules that already exist are left alone.';

                trigger OnAction()
                var
                    CreateLines: Codeunit "KVS Create Time Jnl. Lines";
                begin
                    CreateLines.InsertDefaultGroupingRules();
                    Message(RulesInsertedMsg);
                end;
            }
        }
        area(Navigation)
        {
            action(GroupingRules)
            {
                Caption = 'Grouping Rules';
                Image = Splitlines;
                RunObject = page "KVS Time Grouping Rules";
                ToolTip = 'Opens the fields that make up the grouping key.';
            }
            action(ExternalSystems)
            {
                Caption = 'External Systems';
                Image = Web;
                RunObject = page "KVS External Systems";
                ToolTip = 'Opens the connections time is sent to or comes from - FreeAgent, each client''s Jira or Smartsheet - and their stored secrets.';
            }
            action(LevelMappings)
            {
                Caption = 'Source Level Mapping';
                Image = Relationship;
                RunObject = page "KVS Source Level Mappings";
                ToolTip = 'Opens what each source level means here - which one is the project, the task, the work type and so on.';
            }
            action(SourceMappings)
            {
                Caption = 'Source Value Mapping';
                Image = MapAccounts;
                RunObject = page "KVS Time Source Mappings";
                ToolTip = 'Opens the mappings from source values to projects, project tasks and work types.';
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;

    var
        RulesInsertedMsg: Label 'The default grouping rules are in place.';
}
