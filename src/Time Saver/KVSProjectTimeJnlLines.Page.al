page 70216 "KVS Project Time Jnl. Lines"
{
    Caption = 'Project Time Journal Lines';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "KVS Project Time Jnl. Line";
    // Read-only view of every journal line across all batches, for filtering and
    // analysis before posting. Edits are made in the journal itself.
    Editable = false;
    SourceTableView = sorting("Batch Name", "Date", "Project No.", "Project Task No.");

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Batch Name"; Rec."Batch Name")
                {
                    ToolTip = 'Specifies the journal batch the line is in. Choose it to open the journal on that batch.';

                    trigger OnDrillDown()
                    begin
                        RunJournal();
                    end;
                }
                field("Line No."; Rec."Line No.")
                {
                    ToolTip = 'Specifies the line number within the batch.';
                    Visible = false;
                }
                field("Review Status"; Rec."Review Status")
                {
                    ToolTip = 'Specifies where the line has got to in review. Only Complete lines are posted.';
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ToolTip = 'Specifies whether this line is time, an expense or mileage.';
                }
                field("Date"; Rec."Date")
                {
                    ToolTip = 'Specifies the working day this line covers.';
                }
                field("Week Start Date"; Rec."Week Start Date")
                {
                    ToolTip = 'Specifies the first day of the week this line falls in.';
                    Visible = false;
                }
                field("Week No."; Rec."Week No.")
                {
                    ToolTip = 'Specifies the week number this line falls in.';
                    Visible = false;
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ToolTip = 'Specifies the customer that gets invoiced for this work.';
                }
                field("Project No."; Rec."Project No.")
                {
                    ToolTip = 'Specifies the project the work was done for.';
                }
                field("Project Task No."; Rec."Project Task No.")
                {
                    ToolTip = 'Specifies the project task, which is the budget code the work is charged to.';
                }
                field("Work Type Code"; Rec."Work Type Code")
                {
                    ToolTip = 'Specifies the work type, mapped from the source tag.';
                }
                field("Work Item"; Rec."Work Item")
                {
                    ToolTip = 'Specifies the piece of work these entries were grouped by.';
                }
                field("Resource No."; Rec."Resource No.")
                {
                    ToolTip = 'Specifies who did the work.';
                }
                field(Billable; Rec.Billable)
                {
                    ToolTip = 'Specifies whether this line is billable.';
                }
                field("Time Spent (Hrs)"; Rec."Time Spent (Hrs)")
                {
                    ToolTip = 'Specifies the time spent in decimal hours.';
                }
                field("Time Spent (Days)"; Rec."Time Spent (Days)")
                {
                    ToolTip = 'Specifies the time spent in days, using the project''s hours per day.';
                }
                field("Time To Bill (Hrs)"; Rec."Time To Bill (Hrs)")
                {
                    ToolTip = 'Specifies the time to charge the client in decimal hours.';
                }
                field("Time To Bill (Days)"; Rec."Time To Bill (Days)")
                {
                    ToolTip = 'Specifies the time to charge the client in days.';
                }
                field("Work Description"; Rec."Work Description")
                {
                    ToolTip = 'Specifies the combined descriptions from the source entries. Internal.';
                    Visible = false;
                }
                field("Invoice Description"; Rec."Invoice Description")
                {
                    ToolTip = 'Specifies what the client reads on the invoice or timesheet.';
                }
                field("Source Entry Count"; Rec."Source Entry Count")
                {
                    ToolTip = 'Specifies how many source time entries were grouped into this line.';
                }
            }
        }
        area(FactBoxes)
        {
            part(LineDetails; "KVS Time Jnl. Line FactBox")
            {
                SubPageLink = "Batch Name" = field("Batch Name"),
                              "Line No." = field("Line No.");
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
                ToolTip = 'Opens the project time journal on this line''s batch.';

                trigger OnAction()
                begin
                    RunJournal();
                end;
            }
            action(SourceEntries)
            {
                Caption = 'Source Entries';
                Image = Entries;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Shows the raw time entries that were grouped into this line.';

                trigger OnAction()
                var
                    TimeEntry: Record "KVS Time Entry";
                begin
                    TimeEntry.SetRange("Jnl. Batch Name", Rec."Batch Name");
                    TimeEntry.SetRange("Jnl. Line No.", Rec."Line No.");
                    TimeEntry.SetRange(Closed, false);
                    Page.Run(Page::"KVS Time Entries", TimeEntry);
                end;
            }
        }
        area(Navigation)
        {
            action(BatchesAction)
            {
                Caption = 'Batches';
                Image = Journals;
                RunObject = page "KVS Project Time Jnl. Batches";
                ToolTip = 'Opens the list of journal batches.';
            }
        }
    }

    local procedure RunJournal()
    var
        JnlLine: Record "KVS Project Time Jnl. Line";
    begin
        JnlLine.SetRange("Batch Name", Rec."Batch Name");
        Page.Run(Page::"KVS Project Time Journal", JnlLine);
    end;
}
