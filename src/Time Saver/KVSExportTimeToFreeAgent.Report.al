report 70402 "KVS Export Time to FreeAgent"
{
    Caption = 'Export Time to FreeAgent';
    ProcessingOnly = true;
    UseRequestPage = true;
    UsageCategory = Tasks;
    ApplicationArea = All;

    // Picks posted entries by date, project and whether they have been sent, then
    // downloads the workbook for freeagent_push.py. "Open" means no timeslip yet.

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
                    field(ProjectFilterField; ProjectFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Project Filter';
                        TableRelation = Job;
                        ToolTip = 'Specifies which projects to include. Leave blank for all.';
                    }
                    field(IncludeField; Include)
                    {
                        ApplicationArea = All;
                        Caption = 'Include';
                        OptionCaption = 'Open (not yet sent),Sent,All';
                        ToolTip = 'Specifies which entries to include. Sent entries go out with their Timeslip ID, so the push tool skips them.';
                    }
                }
            }
        }

        trigger OnOpenPage()
        var
            BaseDate: Date;
        begin
            // Default to the Monday to Sunday of the week just gone.
            BaseDate := WorkDate();
            FromDate := BaseDate - (Date2DWY(BaseDate, 1) - 1) - 7;
            ToDate := FromDate + 6;
            Include := Include::Open;
        end;
    }

    trigger OnPostReport()
    var
        PostedEntry: Record "KVS Project Time Entry";
        FreeAgentExport: Codeunit "KVS FreeAgent Export";
    begin
        if (FromDate = 0D) or (ToDate = 0D) or (ToDate < FromDate) then
            Error(DatesErr);
        PostedEntry.SetRange("Date", FromDate, ToDate);
        if ProjectFilter <> '' then
            PostedEntry.SetFilter("Project No.", ProjectFilter);
        case Include of
            Include::Open:
                PostedEntry.SetRange("FreeAgent Timeslip ID", '');
            Include::Sent:
                PostedEntry.SetFilter("FreeAgent Timeslip ID", '<>%1', '');
        end;
        FreeAgentExport.SetPeriod(FromDate, ToDate);
        FreeAgentExport.Export(PostedEntry);
    end;

    var
        FromDate: Date;
        ToDate: Date;
        ProjectFilter: Text;
        Include: Option Open,Sent,All;
        DatesErr: Label 'Enter a From Date and a To Date that is not before it.';
}
