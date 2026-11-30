pageextension 70006 "KVS Job List" extends "Job List"
{
    actions
    {
        addafter("Ledger E&ntries")
        {
            action("KVS Project Time Entries")
            {
                ApplicationArea = All;
                Caption = 'Project Time Entries';
                Image = Timesheet;
                RunObject = page "KVS Project Time Entries";
                RunPageLink = "Project No." = field("No.");
                RunPageView = sorting("Project No.", "Date") order(descending);
                ToolTip = 'View the posted Time Saver entries for this project - the detailed timesheet record behind billing and the external systems.';
            }
        }
        addafter("Ledger E&ntries_Promoted")
        {
            actionref("KVS Project Time Entries_Promoted"; "KVS Project Time Entries")
            {
            }
        }
    }
}
