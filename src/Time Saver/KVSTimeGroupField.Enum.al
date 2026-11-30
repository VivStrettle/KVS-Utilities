enum 70104 "KVS Time Group Field"
{
    Caption = 'Time Group Field';
    Extensible = true;

    // What the grouping key can be built from. These are levels of detail only -
    // including Source List in the key says nothing about what a List means.

    value(0; "Entry Date")
    {
        Caption = 'Date';
    }
    value(1; "Source Space")
    {
        Caption = 'Source Space';
    }
    value(2; "Source Folder")
    {
        Caption = 'Source Folder';
    }
    value(3; "Source List")
    {
        Caption = 'Source List';
    }
    value(4; "Source Budget Code")
    {
        Caption = 'Source Budget Code';
    }
    value(5; "Source Task")
    {
        Caption = 'Source Task';
    }
    value(6; "Source Category")
    {
        Caption = 'Source Category';
    }
    value(7; "Source User")
    {
        Caption = 'Source User';
    }
    value(8; Billable)
    {
        Caption = 'Billable';
    }
    value(9; "Source Project Code")
    {
        Caption = 'Source Project Code';
    }
}
