page 70215 "KVS Project Time Registers"
{
    Caption = 'Project Time Registers';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = History;
    SourceTable = "KVS Project Time Register";
    SourceTableView = sorting("No.") order(descending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Registers)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the number of the posting run.';
                }
                field("Posted On"; Rec."Posted On")
                {
                    ToolTip = 'Specifies when the batch was posted.';
                }
                field("Posted By"; Rec."Posted By")
                {
                    ToolTip = 'Specifies who posted it.';
                }
                field("Batch Name"; Rec."Batch Name")
                {
                    ToolTip = 'Specifies the journal batch that was posted.';
                }
                field("No. of Entries"; Rec."No. of Entries")
                {
                    ToolTip = 'Specifies how many project time entries the run created.';
                }
                field("Total Hrs Spent"; Rec."Total Hrs Spent")
                {
                    ToolTip = 'Specifies the total time worked in the run.';
                }
                field("Total Hrs to Bill"; Rec."Total Hrs to Bill")
                {
                    ToolTip = 'Specifies the total time to bill in the run.';
                }
                field("From Entry No."; Rec."From Entry No.")
                {
                    ToolTip = 'Specifies the first entry the run created.';
                }
                field("To Entry No."; Rec."To Entry No.")
                {
                    ToolTip = 'Specifies the last entry the run created.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(Entries)
            {
                Caption = 'Project Time Entries';
                Image = Timesheet;
                RunObject = page "KVS Project Time Entries";
                RunPageLink = "Register No." = field("No.");
                ToolTip = 'Shows the entries this posting run created.';
            }
        }
    }
}
