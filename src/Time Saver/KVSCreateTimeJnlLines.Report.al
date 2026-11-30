report 70400 "KVS Create Time Jnl. Lines"
{
    Caption = 'Create Project Time Jnl. Lines';
    ProcessingOnly = true;
    UseRequestPage = true;
    UsageCategory = Tasks;
    ApplicationArea = All;

    dataset
    {
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Destination)
                {
                    Caption = 'Journal';

                    field(BatchNameField; BatchName)
                    {
                        ApplicationArea = All;
                        Caption = 'Batch Name';
                        TableRelation = "KVS Project Time Jnl. Batch";
                        ToolTip = 'Specifies which journal batch the new lines go into.';
                    }
                }
                group(Period)
                {
                    Caption = 'Period';

                    field(FromDateField; FromDate)
                    {
                        ApplicationArea = All;
                        Caption = 'From Date';
                        ToolTip = 'Specifies the first date to pick up unprocessed time entries for. Changing it sets To Date to six days later, which you can then overwrite.';

                        trigger OnValidate()
                        begin
                            // A week is the usual run, so assume one.
                            if FromDate <> 0D then
                                ToDate := FromDate + 6;
                        end;
                    }
                    field(ToDateField; ToDate)
                    {
                        ApplicationArea = All;
                        Caption = 'To Date';
                        ToolTip = 'Specifies the last date to pick up unprocessed time entries for.';
                    }
                }
            }
        }

        trigger OnOpenPage()
        var
            Batch: Record "KVS Project Time Jnl. Batch";
            BaseDate: Date;
        begin
            if BatchName = '' then
                BatchName := Batch.GetDefault();
            if FromDate <> 0D then
                exit;
            // Default to the Monday to Sunday of the week just gone.
            BaseDate := WorkDate();
            FromDate := BaseDate - (Date2DWY(BaseDate, 1) - 1) - 7;
            ToDate := FromDate + 6;
        end;
    }

    trigger OnPostReport()
    var
        CreateLines: Codeunit "KVS Create Time Jnl. Lines";
    begin
        CreateLines.CreateLines(BatchName, FromDate, ToDate);
    end;

    /// <summary>
    /// Pre-fills the batch on the request page - the journal passes the batch it is in.
    /// </summary>
    procedure SetBatch(NewBatchName: Code[10])
    begin
        BatchName := NewBatchName;
    end;

    var
        BatchName: Code[10];
        FromDate: Date;
        ToDate: Date;
}
