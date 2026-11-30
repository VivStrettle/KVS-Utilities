page 70204 "KVS Time Source Mappings"
{
    Caption = 'Source Value Mapping';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "KVS Time Source Mapping";

    layout
    {
        area(Content)
        {
            repeater(Mappings)
            {
                field("Source Type"; Rec."Source Type")
                {
                    ToolTip = 'Specifies which source system this row applies to.';
                }
                field("Source Project Code"; Rec."Source Project Code")
                {
                    ToolTip = 'Specifies the project code this row applies to. Leave blank to apply to any.';
                }
                field("Source Budget Code"; Rec."Source Budget Code")
                {
                    ToolTip = 'Specifies the budget code this row applies to. Leave blank to apply to any. Pair it with a project code - budget codes repeat across projects.';
                }
                field("Source List"; Rec."Source List")
                {
                    ToolTip = 'Specifies the list this row applies to. Leave blank to apply to any.';
                }
                field("Source Task"; Rec."Source Task")
                {
                    ToolTip = 'Specifies the task this row applies to. Leave blank to apply to any.';
                }
                field("Source Category"; Rec."Source Category")
                {
                    ToolTip = 'Specifies the category this row applies to. Leave blank to apply to any.';
                }
                field("Target Type"; Rec."Target Type")
                {
                    ToolTip = 'Specifies what kind of record this row resolves to.';
                }
                field("Target Value"; Rec."Target Value")
                {
                    ToolTip = 'Specifies the record it resolves to. The lookup follows the target type.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the name of the record picked, so two identical codes can be told apart.';
                }
                field(Exclude; Rec.Exclude)
                {
                    ToolTip = 'Specifies that entries matching this row are not processed at all.';
                }
                field("Source Folder"; Rec."Source Folder")
                {
                    ToolTip = 'Specifies the folder this row applies to. Leave blank to apply to any.';
                    Visible = false;
                }
                field("Source Space"; Rec."Source Space")
                {
                    ToolTip = 'Specifies the space this row applies to. Leave blank to apply to any.';
                    Visible = false;
                }
                field("Source User"; Rec."Source User")
                {
                    ToolTip = 'Specifies the user this row applies to - the name as the source system writes it. Leave blank to apply to any.';
                }
                field("Target Project No."; Rec."Target Project No.")
                {
                    ToolTip = 'Specifies the project this row resolves to via its list, which the task lookup filters by.';
                    Visible = false;
                }
            }
        }
    }
}
