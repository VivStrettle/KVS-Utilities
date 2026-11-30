enum 70107 "KVS Source Level Target"
{
    Caption = 'Source Level Target';
    Extensible = true;

    // What a source level becomes in Business Central. Work Item is the odd one out:
    // it is carried through as text rather than resolved to a code, because it is a
    // descriptive attribute, not a level with anything hanging off it.

    value(0; "Not Mapped")
    {
        Caption = 'Not Mapped';
    }
    value(1; Customer)
    {
        Caption = 'Customer';
    }
    value(2; Project)
    {
        Caption = 'Project';
    }
    value(3; "Project Task")
    {
        Caption = 'Project Task';
    }
    value(4; "Work Type")
    {
        Caption = 'Work Type';
    }
    value(5; "Work Item")
    {
        Caption = 'Work Item';
    }
    // Deliberately not "Project Member" - that name already means a table in the KVS
    // Database system, and two things with one name is how confusion starts.
    value(6; Resource)
    {
        Caption = 'Resource';
    }
}
