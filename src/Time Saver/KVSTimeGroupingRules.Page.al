page 70203 "KVS Time Grouping Rules"
{
    Caption = 'Time Grouping Rules';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "KVS Time Grouping Rule";
    SourceTableView = sorting(Sequence);

    layout
    {
        area(Content)
        {
            repeater(Rules)
            {
                field(Sequence; Rec.Sequence)
                {
                    ToolTip = 'Specifies the order this field takes in the grouping key. It affects readability, not the result.';
                }
                field("Group Field"; Rec."Group Field")
                {
                    ToolTip = 'Specifies the field that can take part in the grouping key.';
                }
                field("Include in Key"; Rec."Include in Key")
                {
                    ToolTip = 'Specifies whether entries must match on this field to be grouped onto the same journal line.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InsertDefaults)
            {
                Caption = 'Insert Defaults';
                Image = Default;
                ToolTip = 'Adds the standard grouping rules. Rules that already exist are left alone.';

                trigger OnAction()
                var
                    CreateLines: Codeunit "KVS Create Time Jnl. Lines";
                begin
                    CreateLines.InsertDefaultGroupingRules();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
