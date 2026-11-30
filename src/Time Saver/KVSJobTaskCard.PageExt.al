pageextension 70003 "KVS Job Task Card" extends "Job Task Card"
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
