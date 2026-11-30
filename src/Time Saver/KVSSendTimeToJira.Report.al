report 70401 "KVS Send Time to Jira"
{
    Caption = 'Send Time to Jira';
    ProcessingOnly = true;
    UseRequestPage = true;
    UsageCategory = Tasks;
    ApplicationArea = All;

    // Picks the posted entries for one Jira connection and date range, then sends
    // them directly or downloads a CSV. "Open" means not yet sent to Jira.

    dataset
    {
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(SystemCodeField; SystemCode)
                    {
                        ApplicationArea = All;
                        Caption = 'Jira Connection';
                        TableRelation = "KVS External System" where("System Type" = const(Jira));
                        ToolTip = 'Specifies which Jira the time goes to. Only projects pointing at this connection are included.';
                    }
                    field(FromDateField; FromDate)
                    {
                        ApplicationArea = All;
                        Caption = 'From Date';
                        ToolTip = 'Specifies the first date to include. Changing it sets To Date to six days later.';

                        trigger OnValidate()
                        begin
                            if FromDate <> 0D then
                                ToDate := FromDate + 6;
                        end;
                    }
                    field(ToDateField; ToDate)
                    {
                        ApplicationArea = All;
                        Caption = 'To Date';
                        ToolTip = 'Specifies the last date to include.';
                    }
                    field(IncludeField; Include)
                    {
                        ApplicationArea = All;
                        Caption = 'Include';
                        OptionCaption = 'Open (not yet sent),Sent,All';
                        ToolTip = 'Specifies which entries to include. Sent entries are updated in Jira in place, not duplicated.';
                    }
                    field(MethodField; Method)
                    {
                        ApplicationArea = All;
                        Caption = 'Method';
                        OptionCaption = 'Send directly,Download CSV file';
                        ToolTip = 'Specifies whether to send the worklogs straight to Jira or download an import file.';
                    }
                }
            }
        }

        trigger OnOpenPage()
        var
            ExternalSystem: Record "KVS External System";
            BaseDate: Date;
        begin
            if SystemCode = '' then begin
                ExternalSystem.SetRange("System Type", ExternalSystem."System Type"::Jira);
                ExternalSystem.SetRange(Enabled, true);
                if ExternalSystem.Count() = 1 then begin
                    ExternalSystem.FindFirst();
                    SystemCode := ExternalSystem."Code";
                end;
            end;
            // Default to the Monday to Sunday of the week just gone.
            BaseDate := WorkDate();
            FromDate := BaseDate - (Date2DWY(BaseDate, 1) - 1) - 7;
            ToDate := FromDate + 6;
            Include := Include::Open;
        end;
    }

    trigger OnPostReport()
    var
        ExternalSystem: Record "KVS External System";
        PostedEntry: Record "KVS Project Time Entry";
        TempToSend: Record "KVS Project Time Entry" temporary;
        JiraExport: Codeunit "KVS Jira Export";
    begin
        if SystemCode = '' then
            Error(NoSystemErr);
        ExternalSystem.Get(SystemCode);
        ExternalSystem.TestField("System Type", ExternalSystem."System Type"::Jira);
        ExternalSystem.TestField(Enabled, true);
        if (FromDate = 0D) or (ToDate = 0D) or (ToDate < FromDate) then
            Error(DatesErr);

        PostedEntry.SetRange("Date", FromDate, ToDate);
        PostedEntry.SetFilter("Project No.", ProjectFilter(SystemCode));
        case Include of
            Include::Open:
                PostedEntry.SetRange("Jira Sent On", 0DT);
            Include::Sent:
                PostedEntry.SetFilter("Jira Sent On", '<>%1', 0DT);
        end;

        if not JiraExport.Collect(PostedEntry, SystemCode, Method = Method::Csv, TempToSend) then begin
            Message(NothingMsg, SystemCode, FromDate, ToDate);
            exit;
        end;

        case Method of
            Method::Send:
                if Confirm(SendQst, true, TempToSend.Count(), SystemCode) then
                    JiraExport.SendDirect(ExternalSystem, TempToSend);
            Method::Csv:
                JiraExport.DownloadCsv(SystemCode, FromDate, ToDate, TempToSend);
        end;
    end;

    local procedure ProjectFilter(Code: Code[20]) Filter: Text
    var
        Job: Record Job;
    begin
        Job.SetRange("KVS External System Code", Code);
        if Job.FindSet() then
            repeat
                if Filter <> '' then
                    Filter += '|';
                Filter += '''' + Job."No." + '''';
            until Job.Next() = 0;
        if Filter = '' then
            Error(NoProjectsErr, Code);
    end;

    var
        SystemCode: Code[20];
        FromDate: Date;
        ToDate: Date;
        Include: Option Open,Sent,All;
        Method: Option Send,Csv;
        NoSystemErr: Label 'Choose the Jira connection to send to.';
        DatesErr: Label 'Enter a From Date and a To Date that is not before it.';
        NoProjectsErr: Label 'No project has its External System set to %1.', Comment = '%1 = external system code';
        NothingMsg: Label 'There is no billable time for %1 between %2 and %3 matching these options.', Comment = '%1 = system code, %2 = from date, %3 = to date';
        SendQst: Label 'Send %1 worklog(s) to %2 now?', Comment = '%1 = number of worklogs, %2 = system code';
}
