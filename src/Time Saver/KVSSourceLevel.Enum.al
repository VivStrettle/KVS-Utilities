enum 70106 "KVS Source Level"
{
    Caption = 'Source Level';
    Extensible = true;

    // The containers a time tracker organises work into, named as the source names
    // them. What each one means is configuration, not code - see KVS Source Level Map.

    value(0; " ")
    {
        Caption = ' ';
    }
    value(1; Space)
    {
        Caption = 'Space';
    }
    value(2; Folder)
    {
        Caption = 'Folder';
    }
    value(3; List)
    {
        Caption = 'List';
    }
    value(4; "Budget Code")
    {
        Caption = 'Budget Code';
    }
    value(5; Task)
    {
        Caption = 'Task';
    }
    value(6; Category)
    {
        Caption = 'Category';
    }
    value(7; "User")
    {
        Caption = 'User';
    }
    value(8; "Project Code")
    {
        Caption = 'Project Code';
    }
}
