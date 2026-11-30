pageextension 70001 "KVS Job Task Lines Subform" extends "Job Task Lines Subform"
{
    layout
    {
        addafter(Description)
        {
            field("KVS External Task No."; Rec."KVS External Task No.")
            {
                ApplicationArea = All;
            }
        }
    }
}
