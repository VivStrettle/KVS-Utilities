page 70211 "KVS Time Saver Activities"
{
    Caption = 'Time Saver';
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "KVS Time Saver Cue";
    RefreshOnActivate = true;
    ShowFilter = false;

    layout
    {
        area(Content)
        {
            cuegroup(TimeSaver)
            {
                Caption = 'Time Saver';

                field("Open Time Entries"; Rec."Open Time Entries")
                {
                    ToolTip = 'Specifies how many imported time entries are not yet in a journal.';

                    trigger OnDrillDown()
                    var
                        TimeEntry: Record "KVS Time Entry";
                    begin
                        TimeEntry.SetRange(Closed, false);
                        TimeEntry.SetRange("Jnl. Line No.", 0);
                        Page.Run(Page::"KVS Time Entries", TimeEntry);
                    end;
                }
                field("Time Jnl. Lines"; Rec."Time Jnl. Lines")
                {
                    ToolTip = 'Specifies how many journal lines there are across all batches. Choose it to pick a batch.';

                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"KVS Project Time Jnl. Batches");
                    end;
                }
                field("Hrs Waiting to Post"; Rec."Hrs Waiting to Post")
                {
                    ToolTip = 'Specifies the total time spent on journal lines not yet posted, across all batches.';

                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"KVS Project Time Jnl. Batches");
                    end;
                }
                field("Days to Bill Waiting"; Rec."Days to Bill Waiting")
                {
                    ToolTip = 'Specifies the total time to bill on journal lines not yet posted, in days, across all batches.';

                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"KVS Project Time Jnl. Batches");
                    end;
                }
                field("Posted Hrs to Bill"; Rec."Posted Hrs to Bill")
                {
                    ToolTip = 'Specifies the total time to bill on posted entries waiting to be processed.';

                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"KVS Project Time Entries");
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
