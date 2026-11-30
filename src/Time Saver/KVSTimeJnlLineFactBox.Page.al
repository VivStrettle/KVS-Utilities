page 70210 "KVS Time Jnl. Line FactBox"
{
    Caption = 'Line Details';
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "KVS Project Time Jnl. Line";
    Editable = false;

    // Read-only view of the selected journal line, mainly so the two descriptions
    // can be read in full. Editing stays on the line.

    layout
    {
        area(Content)
        {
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
            field(Weekday; Rec.WeekdayName())
            {
                Caption = 'Weekday';
                ToolTip = 'Specifies the day of the week of the date.';
            }
            field("Week Start Date"; Rec."Week Start Date")
            {
                ToolTip = 'Specifies the first day of the week this line falls in.';
            }
            field("Week No."; Rec."Week No.")
            {
                ToolTip = 'Specifies the week number this line falls in.';
            }
            field("Customer No."; Rec."Customer No.")
            {
                ToolTip = 'Specifies the customer that gets invoiced for this work.';
            }
            field("Resource No."; Rec."Resource No.")
            {
                ToolTip = 'Specifies who did the work.';
            }
            field("Project No."; Rec."Project No.")
            {
                ToolTip = 'Specifies the project the time is for.';
            }
            field("Project Task No."; Rec."Project Task No.")
            {
                ToolTip = 'Specifies the project task (budget) the time is booked against.';
            }
            field("Work Type Code"; Rec."Work Type Code")
            {
                ToolTip = 'Specifies the kind of work.';
            }
            field(Billable; Rec.Billable)
            {
                ToolTip = 'Specifies whether this time is billable.';
                StyleExpr = BillableStyle;
            }
            field(TimeSpentText; Rec.TimeSpentHHMM())
            {
                Caption = 'Time Spent (H:MM)';
                ToolTip = 'Specifies the time spent in hours and minutes.';
            }
            field("Time Spent (Hrs)"; Rec."Time Spent (Hrs)")
            {
                Importance = Additional;
                ToolTip = 'Specifies the time spent in decimal hours.';
            }
            field(TimeToBillText; Rec.TimeToBillHHMM())
            {
                Caption = 'Time To Bill (H:MM)';
                ToolTip = 'Specifies the time to bill in hours and minutes.';
                StyleExpr = ToBillStyle;
            }
            field("Time To Bill (Hrs)"; Rec."Time To Bill (Hrs)")
            {
                Importance = Additional;
                ToolTip = 'Specifies the time to bill in decimal hours.';
                StyleExpr = ToBillStyle;
            }
            field("Source Entry Count"; Rec."Source Entry Count")
            {
                ToolTip = 'Specifies how many source time entries were grouped into this line. Choose the number to see them.';
            }
            group(WorkItemGroup)
            {
                Caption = 'Work Item';

                field("Work Item"; Rec."Work Item")
                {
                    ShowCaption = false;
                    MultiLine = true;
                    ToolTip = 'Specifies the piece of work this line covers - the source task, when Task is mapped to Work Item on Source Level Mapping.';
                }
            }
            group(WorkDescriptionGroup)
            {
                Caption = 'Work Description';

                field("Work Description"; Rec."Work Description")
                {
                    ShowCaption = false;
                    MultiLine = true;
                    ToolTip = 'Specifies the combined descriptions from the source entries, in full.';
                }
                field(TruncatedWarning; TruncatedTxt)
                {
                    ShowCaption = false;
                    Visible = TruncatedVisible;
                    Style = Unfavorable;
                    ToolTip = 'Specifies that the combined source descriptions were longer than the field and were cut off.';
                }
            }
            group(InvoiceDescriptionGroup)
            {
                Caption = 'Invoice Description';

                field("Invoice Description"; Rec."Invoice Description")
                {
                    ShowCaption = false;
                    MultiLine = true;
                    ToolTip = 'Specifies what the client reads on the invoice or timesheet, in full.';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        TruncatedVisible := Rec."Work Desc. Truncated";
        BillableStyle := '';
        if not Rec.Billable then
            BillableStyle := 'Subordinate';
        ToBillStyle := '';
        if Rec.Billable and (Rec."Time To Bill (Mins)" <> Rec."Time Spent (Mins)") then
            ToBillStyle := 'Attention';
    end;

    var
        TruncatedVisible: Boolean;
        BillableStyle: Text;
        ToBillStyle: Text;
        TruncatedTxt: Label 'The source descriptions were longer than 250 characters and have been cut off. Drill down on Source Entry Count to see them all.';
}
