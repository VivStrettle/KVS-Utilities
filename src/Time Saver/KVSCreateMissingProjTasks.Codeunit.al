codeunit 70303 "KVS Create Missing Proj. Tasks"
{
    // Scaffolding for getting started: creates the project tasks (budgets) that the
    // unprocessed time entries refer to but Business Central does not have yet. Once
    // projects and budgets are set up in one place and pushed out to the time
    // tracker, this should not be needed. It never creates projects - a project
    // needs a customer and a decision - it lists the missing ones instead.

    trigger OnRun()
    begin
        CreateFromTimeEntries();
    end;

    var
        NoLevelMsg: Label 'Nothing to do. No source level is mapped to Project Task for any unprocessed entry - set Budget Code to map to Project Task on the Source Level Mapping page.';
        NothingMsg: Label 'All the budget codes on unprocessed time entries already exist as project tasks.';
        NothingCheckedMsg: Label 'No project tasks were created, because none of the entries with a budget code could be matched to a project.';
        NoProjectLevelMsg: Label '\No source level is mapped to Project for %1. On the Source Level Mapping page, set Project Code to map to Project.', Comment = '%1 = source type, e.g. ClickUp';
        ConfirmQst: Label 'Create %1 project task(s)?\\%2', Comment = '%1 = number of tasks, %2 = list of project / task / description lines';
        DoneMsg: Label '%1 project task(s) created.', Comment = '%1 = number of tasks created';
        MissingProjectsMsg: Label '\\These project codes have no project in Business Central, so their budgets were not created:\%1\Create the projects (or map the codes) and run this again.', Comment = '%1 = list of project codes';
        TooLongMsg: Label '\\These budget codes are longer than 20 characters and cannot be a task number:\%1', Comment = '%1 = list of budget codes';
        LineTxt: Label '%1 / %2 - %3', Locked = true, Comment = '%1 = project, %2 = task, %3 = description';
        BlankProjectTxt: Label '(no project code)';

    procedure CreateFromTimeEntries()
    var
        TimeEntry: Record "KVS Time Entry";
        JobTask: Record "Job Task";
        Resolver: Codeunit "KVS Resolve Time Target";
        ToCreate: Dictionary of [Text, Text];
        MissingProjects: List of [Text];
        TooLong: List of [Text];
        ProjectNo: Code[20];
        TaskNo: Code[20];
        BudgetValue: Text;
        ProjectValue: Text;
        TaskKey: Text;
        TaskDescription: Text;
        Summary: TextBuilder;
        Notes: Text;
        Created: Integer;
        Checked: Integer;
        AnyBudget: Boolean;
        UnmappedSources: List of [Text];
    begin
        TimeEntry.SetRange(Closed, false);
        TimeEntry.SetRange("Jnl. Batch Name", '');
        TimeEntry.SetRange("Entry Type", Enum::"KVS Entry Type"::Time);
        if TimeEntry.FindSet() then
            repeat
                BudgetValue := Resolver.SourceValue(TimeEntry, Enum::"KVS Source Level Target"::"Project Task");
                if BudgetValue <> '' then begin
                    AnyBudget := true;
                    ProjectNo := Resolver.Resolve(TimeEntry, Enum::"KVS Source Level Target"::Project, '');
                    if (ProjectNo = '') and not Resolver.IsLevelMapped(TimeEntry."Source Type", Enum::"KVS Source Level Target"::Project) then begin
                        if not UnmappedSources.Contains(Format(TimeEntry."Source Type")) then
                            UnmappedSources.Add(Format(TimeEntry."Source Type"));
                    end else
                    if ProjectNo = '' then begin
                        ProjectValue := Resolver.SourceValue(TimeEntry, Enum::"KVS Source Level Target"::Project);
                        if ProjectValue = '' then
                            ProjectValue := BlankProjectTxt;
                        if not MissingProjects.Contains(ProjectValue) then
                            MissingProjects.Add(ProjectValue);
                    end else begin
                        Checked += 1;
                        if Resolver.Resolve(TimeEntry, Enum::"KVS Source Level Target"::"Project Task", ProjectNo) = '' then
                            if StrLen(BudgetValue) > MaxStrLen(TaskNo) then begin
                                if not TooLong.Contains(BudgetValue) then
                                    TooLong.Add(BudgetValue);
                            end else begin
                                TaskNo := CopyStr(UpperCase(BudgetValue), 1, MaxStrLen(TaskNo));
                                TaskKey := ProjectNo + '|' + TaskNo;
                                if not ToCreate.ContainsKey(TaskKey) then
                                    ToCreate.Add(TaskKey, TaskName(TimeEntry, BudgetValue));
                            end;
                    end;
                end;
            until TimeEntry.Next() = 0;

        if not AnyBudget then begin
            Message(NoLevelMsg);
            exit;
        end;

        Notes := ListNote(NoProjectLevelMsg, UnmappedSources) + ListNote(MissingProjectsMsg, MissingProjects) + ListNote(TooLongMsg, TooLong);

        if ToCreate.Count() = 0 then begin
            if Checked = 0 then
                Message(NothingCheckedMsg + Notes)
            else
                Message(NothingMsg + Notes);
            exit;
        end;

        foreach TaskKey in ToCreate.Keys() do begin
            SplitKey(TaskKey, ProjectNo, TaskNo);
            Summary.AppendLine(StrSubstNo(LineTxt, ProjectNo, TaskNo, ToCreate.Get(TaskKey)));
        end;
        if not Confirm(ConfirmQst + Notes, true, ToCreate.Count(), Summary.ToText()) then
            exit;

        foreach TaskKey in ToCreate.Keys() do begin
            SplitKey(TaskKey, ProjectNo, TaskNo);
            TaskDescription := ToCreate.Get(TaskKey);
            JobTask.Init();
            JobTask."Job No." := ProjectNo;
            JobTask.Validate("Job Task No.", TaskNo);
            JobTask.Description := CopyStr(TaskDescription, 1, MaxStrLen(JobTask.Description));
            // Job Task Type is left at its default, Posting, so time can post to it.
            JobTask.Insert(true);
            Created += 1;
        end;

        Message(DoneMsg, Created);
    end;

    /// <summary>
    /// The budget name from the source if it sent one, otherwise the code itself.
    /// </summary>
    local procedure TaskName(TimeEntry: Record "KVS Time Entry"; BudgetValue: Text): Text
    begin
        if TimeEntry."Source Budget Name" <> '' then
            exit(TimeEntry."Source Budget Name");
        exit(BudgetValue);
    end;

    local procedure SplitKey(TaskKey: Text; var ProjectNo: Code[20]; var TaskNo: Code[20])
    var
        SeparatorPos: Integer;
    begin
        SeparatorPos := StrPos(TaskKey, '|');
        ProjectNo := CopyStr(CopyStr(TaskKey, 1, SeparatorPos - 1), 1, MaxStrLen(ProjectNo));
        TaskNo := CopyStr(CopyStr(TaskKey, SeparatorPos + 1), 1, MaxStrLen(TaskNo));
    end;

    local procedure ListNote(NoteTemplate: Text; Items: List of [Text]): Text
    var
        Joined: TextBuilder;
        Item: Text;
    begin
        if Items.Count() = 0 then
            exit('');
        foreach Item in Items do begin
            if Joined.Length() > 0 then
                Joined.Append(', ');
            Joined.Append(Item);
        end;
        exit(StrSubstNo(NoteTemplate, Joined.ToText()));
    end;
}
