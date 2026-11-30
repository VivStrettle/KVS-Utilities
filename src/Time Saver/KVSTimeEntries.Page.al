page 70200 "KVS Time Entries"
{
    Caption = 'Time Entries';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "KVS Time Entry";
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry Type"; Rec."Entry Type")
                {
                    ToolTip = 'Specifies whether this is time, an expense or mileage.';
                }
                field("Date"; Rec."Date")
                {
                    ToolTip = 'Specifies the date the entry was recorded against in the source system.';
                }
                field("Start Time"; Rec."Start Time")
                {
                    ToolTip = 'Specifies when the work started.';
                }
                field("End Time"; Rec."End Time")
                {
                    ToolTip = 'Specifies when the work finished.';
                }
                field("Duration (Hrs)"; Rec."Duration (Hrs)")
                {
                    ToolTip = 'Specifies how long the work took in decimal hours.';
                }
                field("Duration (Mins)"; Rec."Duration (Mins)")
                {
                    ToolTip = 'Specifies how long the work took in whole minutes. Totals are summed on this.';
                }
                field("Source Task"; Rec."Source Task")
                {
                    ToolTip = 'Specifies the task the time was logged against in the source system.';
                }
                field("Source Category"; Rec."Source Category")
                {
                    ToolTip = 'Specifies the category on the source entry, which ClickUp calls a tag.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the description as it was written in the source system.';
                }
                field(Billable; Rec.Billable)
                {
                    ToolTip = 'Specifies whether the source system marked this time as billable.';
                }
                field("Source Project Code"; Rec."Source Project Code")
                {
                    ToolTip = 'Specifies the project code on the source entry.';
                }
                field("Source Budget Code"; Rec."Source Budget Code")
                {
                    ToolTip = 'Specifies the budget code on the source entry. Only unique within a project.';
                }
                field("Source Budget Name"; Rec."Source Budget Name")
                {
                    ToolTip = 'Specifies the budget name on the source entry.';
                }
                field("Source List"; Rec."Source List")
                {
                    ToolTip = 'Specifies the list the work sits in. What a list means is set in the source level mapping.';
                }
                field("Source Folder"; Rec."Source Folder")
                {
                    ToolTip = 'Specifies the folder the work sits in.';
                }
                field("Source Space"; Rec."Source Space")
                {
                    ToolTip = 'Specifies the space the work sits in.';
                }
                field("Source User"; Rec."Source User")
                {
                    ToolTip = 'Specifies who recorded the time in the source system.';
                }
                field(Closed; Rec.Closed)
                {
                    ToolTip = 'Specifies whether this entry is finished with - posted, or closed off without posting.';
                }
                field("Jnl. Batch Name"; Rec."Jnl. Batch Name")
                {
                    ToolTip = 'Specifies the journal batch this entry was grouped into.';
                }
                field("Jnl. Line No."; Rec."Jnl. Line No.")
                {
                    ToolTip = 'Specifies the journal line this entry was grouped into.';
                }
                field("Project Time Entry No."; Rec."Project Time Entry No.")
                {
                    ToolTip = 'Specifies the posted entry this ended up in. Blank until the journal line is posted.';
                }
                field("Source Type"; Rec."Source Type")
                {
                    ToolTip = 'Specifies which system the entry came from.';
                    Visible = false;
                }
                field("Source Entry ID"; Rec."Source Entry ID")
                {
                    ToolTip = 'Specifies the identifier the source system gave this time entry. Re-import matches on it.';
                    Visible = false;
                }
                field("Imported On"; Rec."Imported On")
                {
                    ToolTip = 'Specifies when the entry was imported.';
                    Visible = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportExcel)
            {
                Caption = 'Import from Excel';
                Image = ImportExcel;
                ToolTip = 'Imports the Time Entries tab of the ClickUp export. Entries already imported are refreshed unless they have been grouped into a journal.';

                trigger OnAction()
                var
                    ImportTimeExcel: Codeunit "KVS Import Time Excel";
                begin
                    ImportTimeExcel.ImportFromFile();
                    CurrPage.Update(false);
                end;
            }
            action(CreateLines)
            {
                Caption = 'Create Journal Lines';
                Image = CreateDocument;
                ToolTip = 'Groups unprocessed time entries into project time journal lines.';

                trigger OnAction()
                begin
                    Report.Run(Report::"KVS Create Time Jnl. Lines");
                end;
            }
            action(CreateMissingTasks)
            {
                Caption = 'Create Missing Project Tasks';
                Image = TaskList;
                ToolTip = 'Creates the project tasks that unprocessed time entries refer to by budget code but that do not exist yet. Shows what it will create first.';
                RunObject = codeunit "KVS Create Missing Proj. Tasks";
            }
            action(ReleaseOrphans)
            {
                Caption = 'Release Orphaned Entries';
                Image = UnApply;
                ToolTip = 'Frees entries still marked as grouped into a journal line that has since been deleted, so they can be re-imported and grouped again.';

                trigger OnAction()
                begin
                    Message(ReleasedMsg, Rec.ReleaseOrphans());
                    CurrPage.Update(false);
                end;
            }
            action(ShowUnprocessed)
            {
                Caption = 'Show Unprocessed Only';
                Image = FilterLines;
                ToolTip = 'Filters down to entries that are neither in a journal nor closed.';

                trigger OnAction()
                begin
                    Rec.SetRange("Jnl. Batch Name", '');
                    Rec.SetRange(Closed, false);
                    CurrPage.Update(false);
                end;
            }
            action(ShowAll)
            {
                Caption = 'Show All';
                Image = ClearFilter;
                ToolTip = 'Removes the filter and shows every imported time entry.';

                trigger OnAction()
                begin
                    Rec.SetRange("Jnl. Batch Name");
                    Rec.SetRange(Closed);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(LevelMappings)
            {
                Caption = 'Source Level Mapping';
                Image = Relationship;
                RunObject = page "KVS Source Level Mappings";
                ToolTip = 'Sets which of the source levels means customer, project, budget and so on.';
            }
            action(ValueMappings)
            {
                Caption = 'Source Value Mapping';
                Image = MapAccounts;
                RunObject = page "KVS Time Source Mappings";
                ToolTip = 'Maps each source value to the code it becomes here.';
            }
        }
    }

    var
        ReleasedMsg: Label '%1 entries released. They can now be re-imported and grouped again.', Comment = '%1 = number of entries released';
}
