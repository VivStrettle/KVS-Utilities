pageextension 70005 "KVS Resource Card" extends "Resource Card"
{
    layout
    {
        addafter("Search Name")
        {
            field("KVS E-Mail"; Rec."KVS E-Mail")
            {
                ApplicationArea = All;
            }
        }
    }
}
