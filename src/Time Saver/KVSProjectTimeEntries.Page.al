page 70208 "KVS Project Time Entries"
{
    Caption = 'Project Time Entries';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = History;
    SourceTable = "KVS Project Time Entry";
    Editable = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Date"; Rec."Date")
                {
                    ToolTip = 'Specifies the working day this entry covers.';
                }
                field("Week No."; Rec."Week No.")
                {
                    ToolTip = 'Specifies the week number this entry falls in.';
                }
                field("Resource No."; Rec."Resource No.")
                {
                    ToolTip = 'Specifies who did the work.';
                }
                field("Project No."; Rec."Project No.")
                {
                    ToolTip = 'Specifies the project the work was done for.';
                }
                field("Project Task No."; Rec."Project Task No.")
                {
                    ToolTip = 'Specifies the project task, which is the budget the work is charged to. Can be corrected after posting.';
                }
                field("Work Type Code"; Rec."Work Type Code")
                {
                    ToolTip = 'Specifies the work type.';
                }
                field("Work Item"; Rec."Work Item")
                {
                    ToolTip = 'Specifies the piece of work, carried through from the source.';
                }
                field(Billable; Rec.Billable)
                {
                    ToolTip = 'Specifies whether this time is billable.';
                }
                field(TimeSpentText; Rec.TimeSpentHHMM())
                {
                    Caption = 'Time Spent';
                    ToolTip = 'Specifies the time worked, in hours and minutes.';
                }
                field("Time Spent (Hrs)"; Rec."Time Spent (Hrs)")
                {
                    ToolTip = 'Specifies the time worked, in decimal hours.';
                }
                field("Time Spent (Days)"; Rec."Time Spent (Days)")
                {
                    ToolTip = 'Specifies the time worked, in days.';
                    Visible = false;
                }
                field(TimeToBillText; Rec.TimeToBillHHMM())
                {
                    Caption = 'Time To Bill';
                    ToolTip = 'Specifies the time charged, in hours and minutes.';
                }
                field("Time To Bill (Hrs)"; Rec."Time To Bill (Hrs)")
                {
                    ToolTip = 'Specifies the time charged for this entry.';
                }
                field("Time To Bill (Days)"; Rec."Time To Bill (Days)")
                {
                    ToolTip = 'Specifies the time charged for this entry, in days.';
                }
                field("Work Description"; Rec."Work Description")
                {
                    ToolTip = 'Specifies the internal description combined from the source entries.';
                    Visible = false;
                }
                field("Source Entry Count"; Rec."Source Entry Count")
                {
                    ToolTip = 'Specifies how many imported time entries make up this entry. Choose the number to see them.';
                }
                field("Invoice Description"; Rec."Invoice Description")
                {
                    ToolTip = 'Specifies what the client reads. Still editable after posting.';
                }
                field("FreeAgent Sent On"; Rec."FreeAgent Sent On")
                {
                    ToolTip = 'Specifies when this entry reached FreeAgent. Blank means it has not.';
                }
                field("FreeAgent Timeslip ID"; Rec."FreeAgent Timeslip ID")
                {
                    ToolTip = 'Specifies the FreeAgent timeslip this entry was sent as.';
                }
                field("FreeAgent Last Error"; Rec."FreeAgent Last Error")
                {
                    ToolTip = 'Specifies why the last attempt to send this entry to FreeAgent did not succeed.';
                    Style = Unfavorable;
                }
                field("Smartsheet Sent On"; Rec."Smartsheet Sent On")
                {
                    ToolTip = 'Specifies when this entry reached Smartsheet. Blank means it has not.';
                }
                field("Jira Issue Key"; Rec."Jira Issue Key")
                {
                    ToolTip = 'Specifies the Jira issue this entry is logged against.';
                }
                field("Jira Sent On"; Rec."Jira Sent On")
                {
                    ToolTip = 'Specifies when this entry reached Jira. Blank means it has not.';
                }
                field("Jira Worklog ID"; Rec."Jira Worklog ID")
                {
                    ToolTip = 'Specifies the Jira worklog this entry was sent as. Re-sending updates this worklog rather than creating another.';
                    Visible = false;
                }
                field("Jira Last Error"; Rec."Jira Last Error")
                {
                    ToolTip = 'Specifies why the last send to Jira did not succeed.';
                    Style = Unfavorable;
                }
                field("Source Batch Name"; Rec."Source Batch Name")
                {
                    ToolTip = 'Specifies the journal batch this entry was posted from.';
                    Visible = false;
                }
                field("Register No."; Rec."Register No.")
                {
                    ToolTip = 'Specifies the posting run that created this entry.';
                }
                field("Posted On"; Rec."Posted On")
                {
                    ToolTip = 'Specifies when the journal line was posted.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ExportFreeAgent)
            {
                Caption = 'Export to FreeAgent';
                Image = ExportToExcel;
                ToolTip = 'Downloads billable entries for a date range, in the layout the FreeAgent push tool reads.';

                trigger OnAction()
                begin
                    Report.RunModal(Report::"KVS Export Time to FreeAgent");
                end;
            }
            action(SourceEntries)
            {
                Caption = 'Source Entries';
                Image = EntriesList;
                RunObject = page "KVS Time Entries";
                RunPageLink = "Project Time Entry No." = field("Entry No.");
                ToolTip = 'Shows the imported time entries this posted entry was made from.';
            }
            action(SendJira)
            {
                Caption = 'Send to Jira';
                Image = SendTo;
                ToolTip = 'Sends billable time for a Jira connection and date range as worklogs - directly, or as a CSV file. Entries already sent are updated in place.';

                trigger OnAction()
                begin
                    Report.RunModal(Report::"KVS Send Time to Jira");
                    CurrPage.Update(false);
                end;
            }
            action(ClearJiraExport)
            {
                Caption = 'Clear Jira Details';
                Image = UnApply;
                ToolTip = 'Clears the Jira export on the selected entries so they are exported again. Use when the file was not imported or the worklogs were removed from Jira.';

                trigger OnAction()
                var
                    SelectedEntries: Record "KVS Project Time Entry";
                    JiraExport: Codeunit "KVS Jira Export";
                begin
                    CurrPage.SetSelectionFilter(SelectedEntries);
                    JiraExport.ClearExport(SelectedEntries);
                    CurrPage.Update(false);
                end;
            }
            action(ImportFreeAgentResults)
            {
                Caption = 'Import FreeAgent Results';
                Image = ImportExcel;
                ToolTip = 'Reads the workbook back after the push tool has run and records the timeslip ID, or the error, against each entry.';

                trigger OnAction()
                var
                    ImportResults: Codeunit "KVS FreeAgent Import Results";
                begin
                    ImportResults.ImportFromFile();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
