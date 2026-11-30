table 70007 "KVS Source Level Mapping"
{
    Caption = 'KVS Source Level Mapping';
    DataClassification = CustomerContent;

    // Mapping one: what each of the source's levels means here. This varies by
    // connection, not by source system - one Jira site uses a Space per customer,
    // the next uses one per project.

    fields
    {
        field(1; "Source Type"; Enum "KVS Time Source Type")
        {
            Caption = 'Source Type';
        }
        field(2; Level; Enum "KVS Source Level")
        {
            Caption = 'Level';
        }
        field(10; "Maps To"; Enum "KVS Source Level Target")
        {
            Caption = 'Maps To';
            // Value mapping rows carry their own Target Type, so changing what a level
            // means does not rewrite them. Review the value mapping after changing this.
        }
    }

    keys
    {
        key(PK; "Source Type", Level)
        {
            Clustered = true;
        }
        key(Target; "Source Type", "Maps To")
        {
        }
    }

    /// <summary>
    /// The level that carries a given meaning for this source, if any.
    /// </summary>
    procedure LevelFor(SourceType: Enum "KVS Time Source Type"; Target: Enum "KVS Source Level Target") Level: Enum "KVS Source Level"
    var
        LevelMapping: Record "KVS Source Level Mapping";
    begin
        LevelMapping.SetCurrentKey("Source Type", "Maps To");
        LevelMapping.SetRange("Source Type", SourceType);
        LevelMapping.SetRange("Maps To", Target);
        if LevelMapping.FindFirst() then
            exit(LevelMapping.Level);
    end;
}
