page 70207 "KVS Source Level Mappings"
{
    Caption = 'Source Level Mapping';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "KVS Source Level Mapping";

    layout
    {
        area(Content)
        {
            repeater(Levels)
            {
                field("Source Type"; Rec."Source Type")
                {
                    ToolTip = 'Specifies the system these levels come from.';
                }
                field(Level; Rec.Level)
                {
                    ToolTip = 'Specifies the source level, named as the source names it.';
                }
                field("Maps To"; Rec."Maps To")
                {
                    ToolTip = 'Specifies what this level means here. Leave as Not Mapped for levels you do not use.';
                }
            }
        }
    }
}
