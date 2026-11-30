codeunit 70302 "KVS Resolve Time Target"
{
    // Turns a time entry's source values into Business Central codes. A value mapping
    // row wins if there is one; otherwise the source value is tried as the code
    // itself, so a source that already uses the BC codes - project code AMC-01 is
    // project AMC-01, budget BC-001 is its task BC-001 - needs no mapping rows at all.
    // Which source level carries each meaning comes from the Source Level Mapping.

    /// <summary>
    /// The BC code for Target. ProjectNo is only used for Project Task, because a task
    /// code means nothing without its project.
    /// </summary>
    procedure Resolve(TimeEntry: Record "KVS Time Entry"; Target: Enum "KVS Source Level Target"; ProjectNo: Code[20]): Code[20]
    var
        ValueMapping: Record "KVS Time Source Mapping";
        Matched: Record "KVS Time Source Mapping";
    begin
        if ValueMapping.Resolve(TimeEntry, Target, Matched) then
            exit(Matched."Target Value");
        exit(DirectMatch(TimeEntry, Target, ProjectNo));
    end;

    /// <summary>
    /// The raw source value at whichever level is mapped to Target, or blank.
    /// </summary>
    procedure SourceValue(TimeEntry: Record "KVS Time Entry"; Target: Enum "KVS Source Level Target"): Text[100]
    var
        LevelMapping: Record "KVS Source Level Mapping";
        Level: Enum "KVS Source Level";
    begin
        Level := LevelMapping.LevelFor(TimeEntry."Source Type", Target);
        if Level = Enum::"KVS Source Level"::" " then
            exit('');
        exit(TimeEntry.LevelValue(Level));
    end;

    /// <summary>
    /// True when some source level is mapped to Target for this source type.
    /// </summary>
    procedure IsLevelMapped(SourceType: Enum "KVS Time Source Type"; Target: Enum "KVS Source Level Target"): Boolean
    var
        LevelMapping: Record "KVS Source Level Mapping";
    begin
        exit(LevelMapping.LevelFor(SourceType, Target) <> Enum::"KVS Source Level"::" ");
    end;

    local procedure DirectMatch(TimeEntry: Record "KVS Time Entry"; Target: Enum "KVS Source Level Target"; ProjectNo: Code[20]): Code[20]
    var
        Customer: Record Customer;
        Job: Record Job;
        JobTask: Record "Job Task";
        WorkType: Record "Work Type";
        Resource: Record Resource;
        Value: Text;
        CodeValue: Code[20];
    begin
        Value := SourceValue(TimeEntry, Target);
        if Value = '' then
            exit('');

        // A time tracker names people, not resource numbers, so a user is also
        // matched on the resource's name - but only when exactly one resource has it.
        if Target = Enum::"KVS Source Level Target"::Resource then begin
            if StrLen(Value) <= MaxStrLen(CodeValue) then
                if Resource.Get(CopyStr(UpperCase(Value), 1, MaxStrLen(CodeValue))) then
                    exit(Resource."No.");
            Resource.SetRange(Name, CopyStr(Value, 1, MaxStrLen(Resource.Name)));
            if Resource.Count() = 1 then begin
                Resource.FindFirst();
                exit(Resource."No.");
            end;
            exit('');
        end;

        if StrLen(Value) > MaxStrLen(CodeValue) then
            exit('');
        CodeValue := CopyStr(UpperCase(Value), 1, MaxStrLen(CodeValue));

        case Target of
            Enum::"KVS Source Level Target"::Customer:
                if Customer.Get(CodeValue) then
                    exit(CodeValue);
            Enum::"KVS Source Level Target"::Project:
                if Job.Get(CodeValue) then
                    exit(CodeValue);
            Enum::"KVS Source Level Target"::"Project Task":
                if ProjectNo <> '' then
                    if JobTask.Get(ProjectNo, CodeValue) then
                        exit(CodeValue);
            Enum::"KVS Source Level Target"::"Work Type":
                if StrLen(CodeValue) <= MaxStrLen(WorkType.Code) then
                    if WorkType.Get(CodeValue) then
                        exit(CodeValue);
        end;
        exit('');
    end;
}
