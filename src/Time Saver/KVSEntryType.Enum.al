enum 70108 "KVS Entry Type"
{
    Caption = 'Entry Type';
    Extensible = true;

    // Time is value 0 so an entry that says nothing is time, which is what everything
    // currently is. Expense and Mileage are carried through the whole chain now; the
    // fields they need - expense type, G/L account, amount - come later.

    value(0; Time)
    {
        Caption = 'Time';
    }
    value(1; Expense)
    {
        Caption = 'Expense';
    }
    value(2; Mileage)
    {
        Caption = 'Mileage';
    }
}
