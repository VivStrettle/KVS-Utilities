page 70206 "KVS Project Time Jnl. Batches"
{
    Caption = 'Project Time Journal Batches';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "KVS Project Time Jnl. Batch";

    layout
    {
        area(Content)
        {
            repeater(Batches)
            {
                field(Name; Rec.Name)
                {
                    ToolTip = 'Specifies the name of the batch. Choose it to open the journal on this batch.';

                    // Fires when the list is in view mode, where the name shows as a
                    // link. In Edit List mode the name stays editable as normal.
                    trigger OnDrillDown()
                    begin
                        OpenJournal();
                    end;
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies what this batch is for, such as the week it covers.';
                }
                field("No. of Lines"; Rec."No. of Lines")
                {
                    ToolTip = 'Specifies how many journal lines are waiting in this batch.';
                }
                field("Total Hrs Spent"; Rec."Total Hrs Spent")
                {
                    ToolTip = 'Specifies the total hours spent across the lines in this batch.';
                }
                field("Total Hrs to Bill"; Rec."Total Hrs to Bill")
                {
                    ToolTip = 'Specifies the total hours to bill across the lines in this batch.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OpenJournal)
            {
                Caption = 'Edit Journal';
                Image = Journal;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Opens the project time journal on this batch.';

                trigger OnAction()
                begin
                    OpenJournal();
                end;
            }
        }
    }

    local procedure OpenJournal()
    var
        JnlLine: Record "KVS Project Time Jnl. Line";
    begin
        JnlLine.SetRange("Batch Name", Rec.Name);
        Page.Run(Page::"KVS Project Time Journal", JnlLine);
    end;
}
