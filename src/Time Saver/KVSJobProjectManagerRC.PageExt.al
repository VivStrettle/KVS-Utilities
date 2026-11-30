pageextension 70004 "KVS Job Project Manager RC" extends "Job Project Manager RC"
{
    layout
    {
        addafter(Control33)
        {
            part(KVSTimeSaverActivities; "KVS Time Saver Activities")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addlast(Sections)
        {
            group(KVSTimeSaver)
            {
                Caption = 'Time Saver';

                action(KVSTimeEntries)
                {
                    ApplicationArea = All;
                    Caption = 'Time Entries';
                    RunObject = page "KVS Time Entries";
                    ToolTip = 'Source time entries as imported, read-only.';
                }
                action(KVSJournal)
                {
                    ApplicationArea = All;
                    Caption = 'Project Time Journal';
                    RunObject = page "KVS Project Time Journal";
                    ToolTip = 'Grouped lines to review and edit before posting.';
                }
                action(KVSPostedEntries)
                {
                    ApplicationArea = All;
                    Caption = 'Project Time Entries';
                    RunObject = page "KVS Project Time Entries";
                    ToolTip = 'Posted project time entries.';
                }
                action(KVSSetup)
                {
                    ApplicationArea = All;
                    Caption = 'Time Saver Setup';
                    RunObject = page "KVS Time Saver Setup";
                    ToolTip = 'Week start, week numbering, day boundary and defaults.';
                }
            }
        }
    }
}
