pageextension 70002 "KVS Job Task Lines" extends "Job Task Lines"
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
