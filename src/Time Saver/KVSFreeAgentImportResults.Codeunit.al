codeunit 70307 "KVS FreeAgent Import Results"
{
    Permissions = tabledata "KVS Project Time Entry" = rm;

    // Reads the workbook back after freeagent_push.py has run and records the outcome
    // on each posted entry, matched on the BC Entry No. column: the timeslip ID and
    // when it was sent, or the error the push tool wrote in Status.

    trigger OnRun()
    begin
        ImportFromFile();
    end;

    var
        Columns: Dictionary of [Text, Integer];
        DialogTitleTxt: Label 'Import FreeAgent push results';
        FileFilterTxt: Label 'Excel files (*.xlsx)|*.xlsx', Locked = true;
        MissingColumnErr: Label 'Row 1 of the sheet has no "%1" column. Choose the workbook exported from Business Central after the push tool has run.', Comment = '%1 = column heading';
        ResultMsg: Label 'FreeAgent results imported.\\Sent: %1\Failed or skipped: %2\Not yet pushed: %3\Not found in Business Central: %4', Comment = '%1 = sent, %2 = errors, %3 = no status, %4 = unknown entry no.';

    procedure ImportFromFile()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        TempBlob: Codeunit "Temp Blob";
        UploadStream: InStream;
        ReadStream: InStream;
        CopyOut: OutStream;
        FileName: Text;
        SheetName: Text;
    begin
        if not UploadIntoStream(DialogTitleTxt, '', FileFilterTxt, FileName, UploadStream) then
            exit;
        TempBlob.CreateOutStream(CopyOut);
        CopyStream(CopyOut, UploadStream);

        // The push tool reads and saves the first sheet, so that is the one to read.
        TempBlob.CreateInStream(ReadStream);
        SheetName := FirstSheetName(TempBlob);
        TempBlob.CreateInStream(ReadStream);
        TempExcelBuffer.OpenBookStream(ReadStream, SheetName);
        TempExcelBuffer.ReadSheet();

        ApplyResults(TempExcelBuffer);
    end;

    local procedure FirstSheetName(var TempBlob: Codeunit "Temp Blob"): Text
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        TempSheetNames: Record "Name/Value Buffer" temporary;
        ReadStream: InStream;
    begin
        TempBlob.CreateInStream(ReadStream);
        if TempExcelBuffer.GetSheetsNameListFromStream(ReadStream, TempSheetNames) then
            if TempSheetNames.FindFirst() then begin
                if TempSheetNames.Value <> '' then
                    exit(TempSheetNames.Value);
                exit(TempSheetNames.Name);
            end;
        exit('Timeslips');
    end;

    local procedure ApplyResults(var TempExcelBuffer: Record "Excel Buffer" temporary)
    var
        Entry: Record "KVS Project Time Entry";
        RowNo: Integer;
        LastRowNo: Integer;
        EntryNo: Integer;
        TimeslipId: Text;
        Status: Text;
        SentCount: Integer;
        FailedCount: Integer;
        PendingCount: Integer;
        UnknownCount: Integer;
    begin
        ReadHeader(TempExcelBuffer);
        TempExcelBuffer.Reset();
        if not TempExcelBuffer.FindLast() then
            exit;
        LastRowNo := TempExcelBuffer."Row No.";

        for RowNo := 2 to LastRowNo do
            if Evaluate(EntryNo, Cell(TempExcelBuffer, RowNo, 'bc entry no.')) then
                if not Entry.Get(EntryNo) then
                    UnknownCount += 1
                else begin
                    TimeslipId := Cell(TempExcelBuffer, RowNo, 'timeslip id');
                    Status := Cell(TempExcelBuffer, RowNo, 'status');
                    if (TimeslipId <> '') and (UpperCase(Status) = 'OK') then begin
                        Entry."FreeAgent Timeslip ID" := CopyStr(TimeslipId, 1, MaxStrLen(Entry."FreeAgent Timeslip ID"));
                        Entry."FreeAgent Sent On" := SentOn(Cell(TempExcelBuffer, RowNo, 'pushed at'));
                        Entry."FreeAgent Last Error" := '';
                        Entry.Modify();
                        SentCount += 1;
                    end else
                        if Status <> '' then begin
                            Entry."FreeAgent Last Error" := CopyStr(Status, 1, MaxStrLen(Entry."FreeAgent Last Error"));
                            Entry.Modify();
                            FailedCount += 1;
                        end else
                            PendingCount += 1;
                end;

        Message(ResultMsg, SentCount, FailedCount, PendingCount, UnknownCount);
    end;

    /// <summary>
    /// The push tool writes "yyyy-mm-dd hh:mm:ss"; if that cannot be read, now.
    /// </summary>
    local procedure SentOn(Value: Text): DateTime
    var
        Result: DateTime;
    begin
        if Value <> '' then
            if Evaluate(Result, ConvertStr(Value, ' ', 'T'), 9) then
                exit(Result);
        exit(CurrentDateTime());
    end;

    local procedure ReadHeader(var TempExcelBuffer: Record "Excel Buffer" temporary)
    var
        Heading: Text;
    begin
        Clear(Columns);
        TempExcelBuffer.Reset();
        TempExcelBuffer.SetRange("Row No.", 1);
        if TempExcelBuffer.FindSet() then
            repeat
                Heading := LowerCase(DelChr(TempExcelBuffer."Cell Value as Text", '<>', ' '));
                if (Heading <> '') and not Columns.ContainsKey(Heading) then
                    Columns.Add(Heading, TempExcelBuffer."Column No.");
            until TempExcelBuffer.Next() = 0;
        TempExcelBuffer.Reset();

        if not Columns.ContainsKey('bc entry no.') then
            Error(MissingColumnErr, 'BC Entry No.');
        if not Columns.ContainsKey('timeslip id') then
            Error(MissingColumnErr, 'Timeslip ID');
        if not Columns.ContainsKey('status') then
            Error(MissingColumnErr, 'Status');
    end;

    local procedure Cell(var TempExcelBuffer: Record "Excel Buffer" temporary; RowNo: Integer; Heading: Text): Text
    var
        ColumnNo: Integer;
    begin
        if not Columns.Get(Heading, ColumnNo) then
            exit('');
        if TempExcelBuffer.Get(RowNo, ColumnNo) then
            exit(DelChr(TempExcelBuffer."Cell Value as Text", '<>', ' '));
        exit('');
    end;
}
