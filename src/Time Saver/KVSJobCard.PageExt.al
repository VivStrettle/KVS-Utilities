pageextension 70000 "KVS Job Card" extends "Job Card"
{
    layout
    {
        addafter(Description)
        {
            field("KVS External System Code"; Rec."KVS External System Code")
            {
                ApplicationArea = All;
            }
            field("KVS External Project Code"; Rec."KVS External Project Code")
            {
                ApplicationArea = All;
            }
            field("KVS Hours per Day"; Rec."KVS Hours per Day")
            {
                ApplicationArea = All;
            }
        }
    }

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
