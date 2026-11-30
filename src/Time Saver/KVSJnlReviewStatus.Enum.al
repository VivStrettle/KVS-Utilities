enum 70109 "KVS Jnl. Review Status"
{
    Caption = 'Jnl. Review Status';
    Extensible = true;

    // Where a journal line has got to in review. Open means untouched, exactly as
    // Create Lines made it, and is the only status that can be deleted. Any edit or
    // merge moves a line to Reviewing. Only Complete lines post.

    value(0; Open)
    {
        Caption = 'Open';
    }
    value(1; Reviewing)
    {
        Caption = 'Reviewing';
    }
    value(2; Complete)
    {
        Caption = 'Complete';
    }
}
