codeunit 70306 "KVS FreeAgent Export"
{
    // Stage 1 of FreeAgent: writes posted entries to the review workbook layout that
    // freeagent_push.py reads (sheet "Timeslips", columns found by heading), plus a
    // BC Entry No. column so the results can be matched back on import.
    //   Contract/PO No = Project No. (the FreeAgent project's PO reference)
    //   Task           = the ClickUp tag that maps to the Work Type - a reverse of
    //                    the Source Value Mapping, because the FreeAgent task names
    //                    are the ClickUp tags
    //   Hours          = Time To Bill (Hrs)
    //   Description    = Invoice Description, or Work Description if that is blank
    // Only billable time with something to bill is exported; which entries (open,
    // sent or all, and the dates) is decided by report 70402 through the filters.
    // An entry already sent carries its Timeslip ID into the file, so the push tool
    // skips it rather than creating a duplicate.

    var
        SheetNameTxt: Label 'Timeslips', Locked = true;
        FileNameTxt: Label 'freeagent_%1_to_%2_%3.xlsx', Locked = true, Comment = '%1 = from date, %2 = to date, %3 = time of export';
        FileNameNoPeriodTxt: Label 'freeagent_%1.xlsx', Locked = true, Comment = '%1 = date and time of export';
        PeriodFrom: Date;
        PeriodTo: Date;
        NothingMsg: Label 'There are no billable entries matching these options.';
        NoTaskErr: Label 'Entry %1 has no work type, so it has no FreeAgent task. Nothing was exported.', Comment = '%1 = entry no.';

    /// <summary>
    /// Exports the entries within the filters on PostedEntry that are billable, have
    /// time to bill and have no FreeAgent timeslip yet.
    /// </summary>
    procedure Export(var PostedEntry: Record "KVS Project Time Entry")
    var
        Entry: Record "KVS Project Time Entry";
        TempExcelBuffer: Record "Excel Buffer" temporary;
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        FileName: Text;
    begin
        Entry.CopyFilters(PostedEntry);
        Entry.SetRange("Entry Type", Entry."Entry Type"::Time);
        Entry.SetRange(Billable, true);
        Entry.SetFilter("Time To Bill (Hrs)", '>0');
        Entry.SetCurrentKey("Date", "Project No.", "Project Task No.");
        if not Entry.FindSet() then begin
            Message(NothingMsg);
            exit;
        end;

        AddHeader(TempExcelBuffer);
        repeat
            if Entry."Work Type Code" = '' then
                Error(NoTaskErr, Entry."Entry No.");
            AddEntry(TempExcelBuffer, Entry);
        until Entry.Next() = 0;

        TempExcelBuffer.CreateNewBook(SheetNameTxt);
        TempExcelBuffer.WriteSheet('', '', '');
        TempExcelBuffer.CloseBook();

        TempBlob.CreateOutStream(OutStr);
        TempExcelBuffer.SaveToStream(OutStr, true);
        TempBlob.CreateInStream(InStr);
        if (PeriodFrom <> 0D) and (PeriodTo <> 0D) then
            FileName := StrSubstNo(FileNameTxt, IsoDate(PeriodFrom), IsoDate(PeriodTo), Format(Time(), 0, '<Hours24,2><Filler Character,0><Minutes,2>'))
        else
            FileName := StrSubstNo(FileNameNoPeriodTxt, Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2>_<Hours24,2><Minutes,2>'));
        DownloadFromStream(InStr, '', '', '', FileName);
    end;

    /// <summary>
    /// The date range the export covers, used in the file name.
    /// </summary>
    procedure SetPeriod(FromDate: Date; ToDate: Date)
    begin
        PeriodFrom := FromDate;
        PeriodTo := ToDate;
    end;

    local procedure IsoDate(Value: Date): Text
    begin
        exit(Format(Value, 0, '<Year4>-<Month,2>-<Day,2>'));
    end;

    local procedure AddHeader(var TempExcelBuffer: Record "Excel Buffer" temporary)
    begin
        TempExcelBuffer.NewRow();
        AddText(TempExcelBuffer, 'Date', true);
        AddText(TempExcelBuffer, 'Contract/PO No', true);
        AddText(TempExcelBuffer, 'Task', true);
        AddText(TempExcelBuffer, 'Hours', true);
        AddText(TempExcelBuffer, 'Description', true);
        AddText(TempExcelBuffer, 'Send to FreeAgent', true);
        AddText(TempExcelBuffer, 'Timeslip ID', true);
        AddText(TempExcelBuffer, 'Status', true);
        AddText(TempExcelBuffer, 'Pushed At', true);
        AddText(TempExcelBuffer, 'BC Entry No.', true);
    end;

    local procedure AddEntry(var TempExcelBuffer: Record "Excel Buffer" temporary; Entry: Record "KVS Project Time Entry")
    var
        Description: Text;
    begin
        Description := Entry."Invoice Description";
        if Description = '' then
            Description := Entry."Work Description";

        TempExcelBuffer.NewRow();
        AddText(TempExcelBuffer, Format(Entry."Date", 0, '<Year4>-<Month,2>-<Day,2>'), false);
        AddText(TempExcelBuffer, Entry."Project No.", false);
        AddText(TempExcelBuffer, FreeAgentTaskName(Entry."Work Type Code"), false);
        TempExcelBuffer.AddColumn(Entry."Time To Bill (Hrs)", false, '', false, false, false, '0.00', TempExcelBuffer."Cell Type"::Number);
        AddText(TempExcelBuffer, Description, false);
        AddText(TempExcelBuffer, 'Y', false);
        AddText(TempExcelBuffer, Entry."FreeAgent Timeslip ID", false);
        AddText(TempExcelBuffer, '', false);
        AddText(TempExcelBuffer, '', false);
        TempExcelBuffer.AddColumn(Entry."Entry No.", false, '', false, false, false, '0', TempExcelBuffer."Cell Type"::Number);
    end;

    local procedure AddText(var TempExcelBuffer: Record "Excel Buffer" temporary; Value: Text; Bold: Boolean)
    begin
        TempExcelBuffer.AddColumn(Value, false, '', Bold, false, false, '', TempExcelBuffer."Cell Type"::Text);
    end;

    /// <summary>
    /// The ClickUp tag that maps to this Work Type in the Source Value Mapping. If
    /// none does, the work type code itself in lower case - which is the tag when the
    /// work type was matched directly.
    /// </summary>
    local procedure FreeAgentTaskName(WorkTypeCode: Code[10]): Text
    var
        ValueMapping: Record "KVS Time Source Mapping";
    begin
        ValueMapping.SetRange("Source Type", ValueMapping."Source Type"::ClickUp);
        ValueMapping.SetRange("Target Type", ValueMapping."Target Type"::"Work Type");
        ValueMapping.SetRange("Target Value", WorkTypeCode);
        ValueMapping.SetFilter("Source Category", '<>%1', '');
        if ValueMapping.FindFirst() then
            exit(ValueMapping."Source Category");
        exit(LowerCase(WorkTypeCode));
    end;
}
