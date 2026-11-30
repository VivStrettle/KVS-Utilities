codeunit 70301 "KVS Import Time Excel"
{
    Permissions = tabledata "KVS Time Entry" = rim;

    // Reads the Time Entries tab of the ClickUp export into KVS Time Entry. Columns are
    // found by their heading in row 1, not by position, so the export can gain or
    // reorder columns without breaking this. Re-import follows the same rule as the
    // API: match on Source Type + Source Entry ID, refresh anything not yet grouped,
    // leave anything grouped or closed alone.

    trigger OnRun()
    begin
        ImportFromFile();
    end;

    var
        Columns: Dictionary of [Text, Integer];
        DefaultSheetTxt: Label 'Time Entries', Locked = true;
        HiddenFolderTxt: Label 'hidden', Locked = true;
        DialogTitleTxt: Label 'Import ClickUp time export';
        FileFilterTxt: Label 'Excel files (*.xlsx)|*.xlsx', Locked = true;
        NoSheetErr: Label 'No sheet was chosen, so nothing was imported.';
        MissingColumnErr: Label 'Row 1 of the sheet has no "%1" column. The import needs Date, Entry ID, and either Duration (H:MM) or Hours.', Comment = '%1 = column heading';
        BadValueErr: Label 'Row %1: "%2" is not a valid %3.', Comment = '%1 = spreadsheet row number, %2 = cell value, %3 = what was expected, e.g. date';
        DateTxt: Label 'date';
        TimeTxt: Label 'time';
        DurationTxt: Label 'duration (h:mm)';
        NumberTxt: Label 'number';
        ResultMsg: Label 'Import finished.\\New entries: %1\Refreshed from the file: %2\Already grouped or closed, left alone: %3\Rows skipped (totals or no entry ID): %4', Comment = '%1 = new, %2 = refreshed, %3 = locked, %4 = skipped';

    /// <summary>
    /// Asks for the file, picks the sheet and imports it.
    /// </summary>
    procedure ImportFromFile()
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        TempBlob: Codeunit "Temp Blob";
        UploadStream: InStream;
        ReadStream: InStream;
        CopyStreamOut: OutStream;
        FileName: Text;
        SheetName: Text;
    begin
        if not UploadIntoStream(DialogTitleTxt, '', FileFilterTxt, FileName, UploadStream) then
            exit;

        // Held in a blob so the file can be read more than once - once for the sheet
        // list, once for the sheet itself.
        TempBlob.CreateOutStream(CopyStreamOut);
        CopyStream(CopyStreamOut, UploadStream);

        SheetName := ChooseSheet(TempBlob);

        TempBlob.CreateInStream(ReadStream);
        TempExcelBuffer.OpenBookStream(ReadStream, SheetName);
        TempExcelBuffer.ReadSheet();

        ImportBuffer(TempExcelBuffer);
    end;

    local procedure ChooseSheet(var TempBlob: Codeunit "Temp Blob") SheetName: Text
    var
        TempExcelBuffer: Record "Excel Buffer" temporary;
        TempSheetNames: Record "Name/Value Buffer" temporary;
        ReadStream: InStream;
    begin
        TempBlob.CreateInStream(ReadStream);
        if TempExcelBuffer.GetSheetsNameListFromStream(ReadStream, TempSheetNames) then
            if TempSheetNames.FindSet() then
                repeat
                    if (TempSheetNames.Name = DefaultSheetTxt) or (TempSheetNames.Value = DefaultSheetTxt) then
                        exit(DefaultSheetTxt);
                until TempSheetNames.Next() = 0;

        // No Time Entries tab - let the user say which one.
        TempBlob.CreateInStream(ReadStream);
        SheetName := TempExcelBuffer.SelectSheetsNameStream(ReadStream);
        if SheetName = '' then
            Error(NoSheetErr);
    end;

    local procedure ImportBuffer(var TempExcelBuffer: Record "Excel Buffer" temporary)
    var
        Incoming: Record "KVS Time Entry";
        Existing: Record "KVS Time Entry";
        BatchId: Guid;
        RowNo: Integer;
        LastRowNo: Integer;
        EntryId: Text;
        DateValue: Text;
        NewCount: Integer;
        RefreshedCount: Integer;
        LockedCount: Integer;
        SkippedCount: Integer;
    begin
        ReadHeader(TempExcelBuffer);

        TempExcelBuffer.Reset();
        if not TempExcelBuffer.FindLast() then
            exit;
        LastRowNo := TempExcelBuffer."Row No.";
        BatchId := CreateGuid();

        for RowNo := 2 to LastRowNo do begin
            EntryId := Cell(TempExcelBuffer, RowNo, 'entry id');
            DateValue := Cell(TempExcelBuffer, RowNo, 'date');

            // The export ends with a TOTAL row, and a blank line is nothing.
            if (EntryId = '') or (DateValue = '') or (UpperCase(DateValue) = 'TOTAL') then
                SkippedCount += 1
            else begin
                Clear(Incoming);
                FillFromRow(TempExcelBuffer, RowNo, Incoming);
                Incoming."Import Batch ID" := BatchId;

                Existing.Reset();
                Existing.SetCurrentKey("Source Type", "Source Entry ID");
                Existing.SetRange("Source Type", Incoming."Source Type");
                Existing.SetRange("Source Entry ID", Incoming."Source Entry ID");
                if Existing.FindFirst() then begin
                    if Existing.CanRefreshFromSource() then begin
                        Existing.TransferSourceFields(Incoming);
                        Existing."Imported On" := CurrentDateTime();
                        Existing.Modify(true);
                        RefreshedCount += 1;
                    end else
                        LockedCount += 1;
                end else begin
                    Incoming."Imported On" := CurrentDateTime();
                    Incoming.Insert(true);
                    NewCount += 1;
                end;
            end;
        end;

        Message(ResultMsg, NewCount, RefreshedCount, LockedCount, SkippedCount);
    end;

    local procedure FillFromRow(var TempExcelBuffer: Record "Excel Buffer" temporary; RowNo: Integer; var Incoming: Record "KVS Time Entry")
    var
        Folder: Text;
    begin
        Incoming."Source Type" := Enum::"KVS Time Source Type"::ClickUp;
        Incoming."Entry Type" := Enum::"KVS Entry Type"::Time;
        Incoming."Source Entry ID" := CopyStr(Cell(TempExcelBuffer, RowNo, 'entry id'), 1, MaxStrLen(Incoming."Source Entry ID"));

        Incoming."Date" := ParseDate(Cell(TempExcelBuffer, RowNo, 'date'), RowNo);
        Incoming."Start Time" := ParseTime(Cell(TempExcelBuffer, RowNo, 'start'), RowNo);
        Incoming."End Time" := ParseTime(Cell(TempExcelBuffer, RowNo, 'end'), RowNo);

        // Minutes from H:MM are exact; the decimal hours are rounded to two places in
        // the export. Whichever is missing is worked out from the other.
        Incoming."Duration (Mins)" := ParseHMM(Cell(TempExcelBuffer, RowNo, 'duration (h:mm)'), RowNo);
        Incoming."Duration (Hrs)" := ParseDecimal(Cell(TempExcelBuffer, RowNo, 'hours'), RowNo);
        Incoming.BalanceDuration();

        Incoming.Description := CopyStr(Trimmed(Cell(TempExcelBuffer, RowNo, 'description')), 1, MaxStrLen(Incoming.Description));
        Incoming."Source Task" := CopyStr(Cell(TempExcelBuffer, RowNo, 'task'), 1, MaxStrLen(Incoming."Source Task"));
        Incoming."Source List" := CopyStr(Cell(TempExcelBuffer, RowNo, 'list'), 1, MaxStrLen(Incoming."Source List"));

        // ClickUp reports a list that sits outside any folder as being in "hidden".
        Folder := Cell(TempExcelBuffer, RowNo, 'folder');
        if LowerCase(Folder) = HiddenFolderTxt then
            Folder := '';
        Incoming."Source Folder" := CopyStr(Folder, 1, MaxStrLen(Incoming."Source Folder"));

        Incoming."Source Space" := CopyStr(Cell(TempExcelBuffer, RowNo, 'space'), 1, MaxStrLen(Incoming."Source Space"));
        Incoming."Source Category" := CopyStr(Cell(TempExcelBuffer, RowNo, 'tags'), 1, MaxStrLen(Incoming."Source Category"));
        Incoming."Source Project Code" := CopyStr(Cell(TempExcelBuffer, RowNo, 'project code'), 1, MaxStrLen(Incoming."Source Project Code"));
        Incoming."Source Budget Code" := CopyStr(Cell(TempExcelBuffer, RowNo, 'budget code'), 1, MaxStrLen(Incoming."Source Budget Code"));
        Incoming."Source Budget Name" := CopyStr(Cell(TempExcelBuffer, RowNo, 'budget name'), 1, MaxStrLen(Incoming."Source Budget Name"));
        Incoming."Source User" := CopyStr(Cell(TempExcelBuffer, RowNo, 'user'), 1, MaxStrLen(Incoming."Source User"));
        Incoming.Billable := UpperCase(Cell(TempExcelBuffer, RowNo, 'billable')) in ['YES', 'TRUE', '1', 'Y'];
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
                Heading := LowerCase(Trimmed(TempExcelBuffer."Cell Value as Text"));
                if (Heading <> '') and not Columns.ContainsKey(Heading) then
                    Columns.Add(Heading, TempExcelBuffer."Column No.");
            until TempExcelBuffer.Next() = 0;
        TempExcelBuffer.Reset();

        RequireColumn('Date');
        RequireColumn('Entry ID');
        if not (Columns.ContainsKey('duration (h:mm)') or Columns.ContainsKey('hours')) then
            Error(MissingColumnErr, 'Duration (H:MM)');
    end;

    local procedure RequireColumn(Heading: Text)
    begin
        if not Columns.ContainsKey(LowerCase(Heading)) then
            Error(MissingColumnErr, Heading);
    end;

    /// <summary>
    /// The trimmed text in a row under a given heading, or blank if the column or
    /// the cell is not there.
    /// </summary>
    local procedure Cell(var TempExcelBuffer: Record "Excel Buffer" temporary; RowNo: Integer; Heading: Text): Text
    var
        ColumnNo: Integer;
    begin
        if not Columns.Get(Heading, ColumnNo) then
            exit('');
        if TempExcelBuffer.Get(RowNo, ColumnNo) then
            exit(Trimmed(TempExcelBuffer."Cell Value as Text"));
        exit('');
    end;

    local procedure Trimmed(Value: Text): Text
    begin
        exit(DelChr(Value, '<>', ' '));
    end;

    local procedure ParseDate(Value: Text; RowNo: Integer) Result: Date
    begin
        // The export writes yyyy-mm-dd; a cell Excel has turned into a real date
        // arrives in the user's own format.
        if Evaluate(Result, Value, 9) then
            exit;
        if Evaluate(Result, Value) then
            exit;
        Error(BadValueErr, RowNo, Value, DateTxt);
    end;

    local procedure ParseTime(Value: Text; RowNo: Integer) Result: Time
    begin
        if Value = '' then
            exit(0T);
        if StrLen(Value) = 5 then
            Value += ':00';
        if Evaluate(Result, Value, 9) then
            exit;
        if Evaluate(Result, Value) then
            exit;
        Error(BadValueErr, RowNo, Value, TimeTxt);
    end;

    local procedure ParseHMM(Value: Text; RowNo: Integer): Integer
    var
        Hours: Integer;
        Minutes: Integer;
        ColonPos: Integer;
    begin
        if Value = '' then
            exit(0);
        ColonPos := StrPos(Value, ':');
        if ColonPos = 0 then
            Error(BadValueErr, RowNo, Value, DurationTxt);
        if not Evaluate(Hours, CopyStr(Value, 1, ColonPos - 1)) then
            Error(BadValueErr, RowNo, Value, DurationTxt);
        if not Evaluate(Minutes, CopyStr(Value, ColonPos + 1, 2)) then
            Error(BadValueErr, RowNo, Value, DurationTxt);
        exit(Hours * 60 + Minutes);
    end;

    local procedure ParseDecimal(Value: Text; RowNo: Integer) Result: Decimal
    begin
        if Value = '' then
            exit(0);
        if Evaluate(Result, Value, 9) then
            exit;
        if Evaluate(Result, Value) then
            exit;
        Error(BadValueErr, RowNo, Value, NumberTxt);
    end;
}
