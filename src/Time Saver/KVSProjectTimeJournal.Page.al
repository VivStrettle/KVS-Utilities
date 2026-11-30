page 70201 "KVS Project Time Journal"
{
    Caption = 'Project Time Journal';
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = Tasks;
    SourceTable = "KVS Project Time Jnl. Line";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(BatchSelection)
            {
                ShowCaption = false;

                field(CurrentBatchName; CurrentBatchName)
                {
                    Caption = 'Batch Name';
                    TableRelation = "KVS Project Time Jnl. Batch";
                    ToolTip = 'Specifies which journal batch you are working in.';

                    trigger OnValidate()
                    begin
                        ApplyBatchFilter();
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Review Status"; Rec."Review Status")
                {
                    ToolTip = 'Specifies where the line has got to in review. Open is untouched and can be deleted; any edit or merge makes it Reviewing; only Complete lines are posted.';
                    StyleExpr = ReviewStyle;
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
                    Visible = false;
                }
                field("Week No."; Rec."Week No.")
                {
                    ToolTip = 'Specifies the week number this line falls in.';
                    Visible = false;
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
                field(Billable; Rec.Billable)
                {
                    ToolTip = 'Specifies whether this line is billable.';

                    trigger OnValidate()
                    begin
                        // Billable changes Time To Bill; the H:MM column is a page
                        // variable, so it has to be refreshed here.
                        SetStyles();
                    end;
                }
                field(TimeSpentText; TimeSpentText)
                {
                    Caption = 'Time Spent';
                    Editable = false;
                    ToolTip = 'Specifies the total time recorded, in hours and minutes.';
                }
                field("Time Spent (Hrs)"; Rec."Time Spent (Hrs)")
                {
                    ToolTip = 'Specifies the same total in decimal hours.';
                }
                field(TimeToBillText; TimeToBillText)
                {
                    Caption = 'Time To Bill';
                    ToolTip = 'Specifies the time to charge, in hours and minutes. Type 1:30 or 1.5.';
                    StyleExpr = TimeToBillStyle;

                    trigger OnValidate()
                    begin
                        Rec.SetTimeToBillFromText(TimeToBillText);
                        SetStyles();
                    end;
                }
                field("Time To Bill (Hrs)"; Rec."Time To Bill (Hrs)")
                {
                    ToolTip = 'Specifies the time to charge the client. Defaults to the time spent and can be changed.';
                    StyleExpr = TimeToBillStyle;

                    trigger OnValidate()
                    begin
                        SetStyles();
                    end;
                }
                field("Time To Bill (Days)"; Rec."Time To Bill (Days)")
                {
                    ToolTip = 'Specifies the time to charge expressed in days.';
                }
                field("Work Description"; Rec."Work Description")
                {
                    ToolTip = 'Specifies the combined descriptions from the source entries. Internal.';
                }
                field("Invoice Description"; Rec."Invoice Description")
                {
                    ToolTip = 'Specifies what the client reads on the invoice or timesheet.';
                }
                field("Source Entry Count"; Rec."Source Entry Count")
                {
                    ToolTip = 'Specifies how many source time entries were grouped into this line.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ToolTip = 'Specifies the customer that gets invoiced for this work.';
                    Visible = false;
                }
                field("Resource No."; Rec."Resource No.")
                {
                    ToolTip = 'Specifies who did the work. Mapped from the source user.';
                }
                field("Earliest Start Time"; Rec."Earliest Start Time")
                {
                    ToolTip = 'Specifies the earliest start time among the source entries on this line.';
                    Visible = false;
                }
            }
            group(Totals)
            {
                ShowCaption = false;

                field(TotalTimeSpentHrs; TotalTimeSpentHrs)
                {
                    Caption = 'Total Time Spent (Hrs)';
                    DecimalPlaces = 0 : 2;
                    Editable = false;
                    ToolTip = 'Specifies the total time spent on the lines shown, in decimal hours.';
                }
                field(TotalTimeSpentDays; TotalTimeSpentDays)
                {
                    Caption = 'Total Time Spent (Days)';
                    DecimalPlaces = 0 : 2;
                    Editable = false;
                    ToolTip = 'Specifies the total time spent on the lines shown, in days, using each project''s hours per day.';
                }
                field(TotalTimeToBillHrs; TotalTimeToBillHrs)
                {
                    Caption = 'Total Time To Bill (Hrs)';
                    DecimalPlaces = 0 : 2;
                    Editable = false;
                    ToolTip = 'Specifies the total time to bill on the lines shown, in decimal hours.';
                }
                field(TotalTimeToBillDays; TotalTimeToBillDays)
                {
                    Caption = 'Total Time To Bill (Days)';
                    DecimalPlaces = 0 : 2;
                    Editable = false;
                    ToolTip = 'Specifies the total time to bill on the lines shown, in days, using each project''s hours per day.';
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
            action(Post)
            {
                Caption = 'Post';
                Image = Post;
                ShortcutKey = 'F9';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Posts the Complete lines in this batch to project time entries and closes their source time entries. Open and Reviewing lines stay in the journal.';

                trigger OnAction()
                var
                    PostTimeJnl: Codeunit "KVS Post Time Jnl.";
                begin
                    if PostTimeJnl.PostBatch(CurrentBatchName) then
                        CurrPage.Update(false);
                end;
            }
            action(MarkComplete)
            {
                Caption = 'Mark Complete';
                Image = Approve;
                ToolTip = 'Marks the selected lines Complete, ready to post. Lines missing anything posting needs are left as they are and listed.';

                trigger OnAction()
                var
                    SelectedLines: Record "KVS Project Time Jnl. Line";
                begin
                    CurrPage.SetSelectionFilter(SelectedLines);
                    MarkSelectedComplete(SelectedLines);
                    CurrPage.Update(false);
                end;
            }
            action(MarkReviewing)
            {
                Caption = 'Mark Reviewing';
                Image = Questionaire;
                ToolTip = 'Marks the selected lines Reviewing - in progress, not posted, and protected from deletion. Editing a line does this automatically.';

                trigger OnAction()
                var
                    SelectedLines: Record "KVS Project Time Jnl. Line";
                begin
                    CurrPage.SetSelectionFilter(SelectedLines);
                    SetSelectedStatus(SelectedLines, Enum::"KVS Jnl. Review Status"::Reviewing);
                    CurrPage.Update(false);
                end;
            }
            action(Reopen)
            {
                Caption = 'Reopen';
                Image = ReOpen;
                ToolTip = 'Sets the selected lines back to Open.';

                trigger OnAction()
                var
                    SelectedLines: Record "KVS Project Time Jnl. Line";
                begin
                    CurrPage.SetSelectionFilter(SelectedLines);
                    SetSelectedStatus(SelectedLines, Enum::"KVS Jnl. Review Status"::Open);
                    CurrPage.Update(false);
                end;
            }
            action(MergeLines)
            {
                Caption = 'Merge Lines';
                Image = Group;
                ToolTip = 'Merges the selected lines into the first of them. Date, resource, project, task, work type and billable must match. The first line''s descriptions are kept.';

                trigger OnAction()
                var
                    SelectedLines: Record "KVS Project Time Jnl. Line";
                    MergeLines: Codeunit "KVS Merge Time Jnl. Lines";
                begin
                    CurrPage.SetSelectionFilter(SelectedLines);
                    if MergeLines.Merge(SelectedLines) then
                        CurrPage.Update(false);
                end;
            }
            action(CreateLines)
            {
                Caption = 'Create Lines';
                Image = CreateDocument;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Groups unprocessed time entries into journal lines for a date range.';

                trigger OnAction()
                var
                    CreateLinesReport: Report "KVS Create Time Jnl. Lines";
                begin
                    // Start from the batch on screen, not the default one.
                    CreateLinesReport.SetBatch(CurrentBatchName);
                    CreateLinesReport.RunModal();
                    CurrPage.Update(false);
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
            action(SetupAction)
            {
                Caption = 'Time Saver Setup';
                Image = Setup;
                RunObject = page "KVS Time Saver Setup";
                ToolTip = 'Opens the setup for week numbering, the day boundary and defaults.';
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetStyles();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        // Runs on every move and after each edit or refresh, so the totals keep up
        // with changes to Time To Bill and with filters the user sets.
        CalcTotals();
    end;

    trigger OnOpenPage()
    var
        Batch: Record "KVS Project Time Jnl. Batch";
    begin
        if CurrentBatchName = '' then
            CurrentBatchName := Rec.GetFilter("Batch Name");
        if CurrentBatchName = '' then
            CurrentBatchName := Batch.GetDefault();
        ApplyBatchFilter();
        SetStyles();
    end;

    local procedure ApplyBatchFilter()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("Batch Name", CurrentBatchName);
        Rec.FilterGroup(0);
        // The batch can also arrive as an ordinary filter - Edit Journal on the batch
        // list passes one. Left in place, it fights the batch field: switching batch
        // would still filter on the one the page was opened with.
        Rec.SetRange("Batch Name");
        if Rec.FindFirst() then;
    end;

    local procedure SetSelectedStatus(var SelectedLines: Record "KVS Project Time Jnl. Line"; NewStatus: Enum "KVS Jnl. Review Status")
    var
        Line: Record "KVS Project Time Jnl. Line";
    begin
        // Looped rather than ModifyAll, so it behaves the same whether the selection
        // arrives as a filter or as marks.
        if SelectedLines.FindSet() then
            repeat
                Line.Get(SelectedLines."Batch Name", SelectedLines."Line No.");
                Line."Review Status" := NewStatus;
                Line.Modify(true);
            until SelectedLines.Next() = 0;
    end;

    local procedure MarkSelectedComplete(var SelectedLines: Record "KVS Project Time Jnl. Line")
    var
        Line: Record "KVS Project Time Jnl. Line";
        Failures: TextBuilder;
        Reason: Text;
        Marked: Integer;
        Failed: Integer;
    begin
        if SelectedLines.FindSet() then
            repeat
                Line.Get(SelectedLines."Batch Name", SelectedLines."Line No.");
                if Line.TryMarkComplete(Reason) then
                    Marked += 1
                else begin
                    Failed += 1;
                    Failures.AppendLine(StrSubstNo(FailureLineTxt, Line."Line No.", Reason));
                end;
            until SelectedLines.Next() = 0;
        if Failed = 0 then
            Message(MarkedMsg, Marked)
        else
            Message(MarkedWithFailuresMsg, Marked, Failed, Failures.ToText());
    end;

    local procedure CalcTotals()
    var
        Line: Record "KVS Project Time Jnl. Line";
    begin
        // CopyFilters takes the batch filter (group 2) and any user filters, so the
        // totals match the lines on screen.
        Line.CopyFilters(Rec);
        // Days are summed from the lines rather than worked out from the total hours,
        // because hours per day can differ from one project to the next.
        Line.CalcSums("Time Spent (Hrs)", "Time Spent (Days)", "Time To Bill (Hrs)", "Time To Bill (Days)");
        TotalTimeSpentHrs := Line."Time Spent (Hrs)";
        TotalTimeSpentDays := Line."Time Spent (Days)";
        TotalTimeToBillHrs := Line."Time To Bill (Hrs)";
        TotalTimeToBillDays := Line."Time To Bill (Days)";
    end;

    local procedure SetStyles()
    begin
        case Rec."Review Status" of
            Rec."Review Status"::Complete:
                ReviewStyle := 'Favorable';
            Rec."Review Status"::Reviewing:
                ReviewStyle := 'AttentionAccent';
            else
                ReviewStyle := 'Standard';
        end;

        TimeSpentText := Rec.TimeSpentHHMM();
        TimeToBillText := Rec.TimeToBillHHMM();

        // Stands out when the billed time no longer matches the time spent.
        if Rec.Billable and (Rec."Time To Bill (Mins)" <> Rec."Time Spent (Mins)") then
            TimeToBillStyle := 'Attention'
        else
            TimeToBillStyle := 'Standard';
    end;

    var
        CurrentBatchName: Code[10];
        TimeSpentText: Text;
        TimeToBillText: Text;
        TimeToBillStyle: Text;
        ReviewStyle: Text;
        TotalTimeSpentHrs: Decimal;
        TotalTimeSpentDays: Decimal;
        TotalTimeToBillHrs: Decimal;
        TotalTimeToBillDays: Decimal;
        MarkedMsg: Label '%1 line(s) marked Complete.', Comment = '%1 = number of lines';
        MarkedWithFailuresMsg: Label '%1 line(s) marked Complete. %2 could not be:\%3', Comment = '%1 = marked, %2 = not marked, %3 = list of line and reason';
        FailureLineTxt: Label 'Line %1: %2', Comment = '%1 = line no., %2 = reason';
}
