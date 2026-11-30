page 70209 "KVS Time Saver RC"
{
    Caption = 'Time Saver';
    PageType = RoleCenter;
    ApplicationArea = All;

    // Menu only - no parts yet. Launch page for development and the role centre
    // behind the KVS TIME SAVER profile.

    layout
    {
        area(RoleCenter)
        {
            part(Activities; "KVS Time Saver Activities")
            {
            }
        }
    }

    actions
    {
        area(Embedding)
        {
            action(EmbTimeEntries)
            {
                Caption = 'Time Entries';
                RunObject = page "KVS Time Entries";
                ToolTip = 'Source time entries as imported, read-only.';
            }
            action(EmbJournal)
            {
                Caption = 'Project Time Journal';
                RunObject = page "KVS Project Time Journal";
                ToolTip = 'Grouped lines to review and edit before posting.';
            }
            action(EmbPostedEntries)
            {
                Caption = 'Project Time Entries';
                RunObject = page "KVS Project Time Entries";
                ToolTip = 'Posted project time entries.';
            }
        }
        area(Sections)
        {
            group(Daily)
            {
                Caption = 'Time';

                action(TimeEntries)
                {
                    Caption = 'Time Entries';
                    RunObject = page "KVS Time Entries";
                    ToolTip = 'Source time entries as imported, read-only.';
                }
                action(Journal)
                {
                    Caption = 'Project Time Journal';
                    RunObject = page "KVS Project Time Journal";
                    ToolTip = 'Grouped lines to review and edit before posting.';
                }
                action(Batches)
                {
                    Caption = 'Journal Batches';
                    RunObject = page "KVS Project Time Jnl. Batches";
                    ToolTip = 'Project time journal batches.';
                }
                action(Registers)
                {
                    Caption = 'Project Time Registers';
                    RunObject = page "KVS Project Time Registers";
                    ToolTip = 'One line per posting run.';
                }
                action(PostedEntries)
                {
                    Caption = 'Project Time Entries';
                    RunObject = page "KVS Project Time Entries";
                    ToolTip = 'Posted project time entries.';
                }
            }
            group(ProjectsGroup)
            {
                Caption = 'Projects';

                action(Projects)
                {
                    Caption = 'Projects';
                    RunObject = page "Job List";
                    ToolTip = 'Projects, with their tasks (budgets) and external codes.';
                }
                action(ProjectJournals)
                {
                    Caption = 'Project Journals';
                    RunObject = page "Job Journal";
                    ToolTip = 'The standard project journal.';
                }
                action(Resources)
                {
                    Caption = 'Resources';
                    RunObject = page "Resource List";
                    ToolTip = 'The people time is recorded against.';
                }
                action(WorkTypes)
                {
                    Caption = 'Work Types';
                    RunObject = page "Work Types";
                    ToolTip = 'The kinds of work time is classified by.';
                }
            }
            group(SetupGroup)
            {
                Caption = 'Setup';

                action(Setup)
                {
                    Caption = 'Time Saver Setup';
                    RunObject = page "KVS Time Saver Setup";
                    ToolTip = 'Week start, week numbering, day boundary and defaults.';
                }
                action(GroupingRules)
                {
                    Caption = 'Grouping Rules';
                    RunObject = page "KVS Time Grouping Rules";
                    ToolTip = 'Which fields form the grouping key.';
                }
                action(ExternalSystems)
                {
                    Caption = 'External Systems';
                    RunObject = page "KVS External Systems";
                    ToolTip = 'Connections time is sent to or comes from.';
                }
                action(LevelMapping)
                {
                    Caption = 'Source Level Mapping';
                    RunObject = page "KVS Source Level Mappings";
                    ToolTip = 'What each source level means in Business Central.';
                }
                action(ValueMapping)
                {
                    Caption = 'Source Value Mapping';
                    RunObject = page "KVS Time Source Mappings";
                    ToolTip = 'Which source value becomes which Business Central code.';
                }
            }
        }
        area(Processing)
        {
            action(ImportExcel)
            {
                Caption = 'Import Time from Excel';
                Image = ImportExcel;
                ToolTip = 'Imports the Time Entries tab of the ClickUp export.';
                // Role centres cannot have triggers, so this runs the codeunit's OnRun.
                RunObject = codeunit "KVS Import Time Excel";
            }
            action(CreateMissingTasks)
            {
                Caption = 'Create Missing Project Tasks';
                Image = TaskList;
                ToolTip = 'Creates the project tasks that unprocessed time entries refer to by budget code but that do not exist yet.';
                RunObject = codeunit "KVS Create Missing Proj. Tasks";
            }
            action(ExportToFreeAgent)
            {
                Caption = 'Export Time to FreeAgent';
                Image = ExportToExcel;
                ToolTip = 'Downloads billable time for a date range for the FreeAgent push tool.';
                RunObject = report "KVS Export Time to FreeAgent";
            }
            action(SendToJira)
            {
                Caption = 'Send Time to Jira';
                Image = SendTo;
                ToolTip = 'Sends billable time for a Jira connection and date range as worklogs.';
                RunObject = report "KVS Send Time to Jira";
            }
            action(CreateLines)
            {
                Caption = 'Create Journal Lines';
                Image = CreateDocument;
                RunObject = report "KVS Create Time Jnl. Lines";
                ToolTip = 'Groups unprocessed time entries into project time journal lines.';
            }
        }
    }
}
