codeunit 70308 "KVS Jira Export"
{
    Permissions = tabledata "KVS Project Time Entry" = rm;

    // Sends posted entries to one Jira connection as worklogs - directly through the
    // REST API, or as a CSV file. Report 70401 asks for the connection, dates and
    // which entries, then calls Collect followed by SendDirect or DownloadCsv.
    //   Issue           = External Task No. on the project task
    //   Time            = Time To Bill (only billable time with something to bill)
    //   Started         = the date plus the earliest start time (09:00 if none)
    //   Comment         = Invoice Description, or Work Description if blank
    // Direct: the worklog author is whoever owns the API token on the connection
    // (Jira does not allow setting another author). A worklog already sent is
    // updated in place using its stored ID, so re-sending never duplicates.
    // CSV: author from External System Users; no IDs come back, so the user is
    // asked whether to mark the entries as sent.

    var
        FileNameTxt: Label 'jira_%1_%2_to_%3_%4.csv', Locked = true, Comment = '%1 = system code, %2 = from date, %3 = to date, %4 = time of export';
        MissingErr: Label 'Nothing was sent. These entries cannot go to Jira:\\%1', Comment = '%1 = list of entries and what is missing';
        NoTaskKeyTxt: Label 'Entry %1: project task %2 / %3 has no External Task No.', Comment = '%1 = entry no., %2 = project, %3 = task';
        NoEmailTxt: Label 'Entry %1: resource %2 has no External User ID for %3 (and no Time Saver E-Mail).', Comment = '%1 = entry no., %2 = resource no., %3 = external system code';
        NoResourceTxt: Label 'Entry %1: has no resource.', Comment = '%1 = entry no.';
        MarkQst: Label '%1 worklog(s) written to the file. Mark these entries as sent to Jira?\\Say No if the file will not be imported - they will then be picked up again next time.', Comment = '%1 = number of worklogs';
        ClearQst: Label 'Clear the Jira details on %1 entry(ies) so they are sent again as new worklogs?\\Only do this if the worklogs are not in Jira - for example they were deleted there.', Comment = '%1 = number of entries';
        NoSecretErr: Label 'No API token is stored for %1. Open External Systems, select %1 and use Set Secret.', Comment = '%1 = external system code';
        SendResultMsg: Label 'Jira: %1 worklog(s) created, %2 updated, %3 failed.', Comment = '%1 = created, %2 = updated, %3 = failed';
        SendFailedTxt: Label '\\Failed entries show the reason in Jira Last Error.';
        HttpErr: Label 'HTTP %1: %2', Locked = true, Comment = '%1 = status code, %2 = response';
        DefaultStartTime: Time;

    /// <summary>
    /// Fills TempToSend with the entries within the filters on PostedEntry that
    /// belong to SystemCode and have billable time, with the issue key to use. Stops
    /// with a list if any are missing what Jira needs. False if there are none.
    /// </summary>
    procedure Collect(var PostedEntry: Record "KVS Project Time Entry"; SystemCode: Code[20]; CheckAuthor: Boolean; var TempToSend: Record "KVS Project Time Entry" temporary): Boolean
    var
        Entry: Record "KVS Project Time Entry";
        Job: Record Job;
        JobTask: Record "Job Task";
        Problems: TextBuilder;
    begin
        TempToSend.Reset();
        TempToSend.DeleteAll();

        Entry.CopyFilters(PostedEntry);
        Entry.SetRange("Entry Type", Entry."Entry Type"::Time);
        Entry.SetRange(Billable, true);
        Entry.SetFilter("Time To Bill (Mins)", '>0');
        if Entry.FindSet() then
            repeat
                if Job.Get(Entry."Project No.") and (Job."KVS External System Code" = SystemCode) then begin
                    if not JobTask.Get(Entry."Project No.", Entry."Project Task No.") then
                        Clear(JobTask);
                    if JobTask."KVS External Task No." = '' then
                        Problems.AppendLine(StrSubstNo(NoTaskKeyTxt, Entry."Entry No.", Entry."Project No.", Entry."Project Task No."))
                    else
                        if Entry."Resource No." = '' then
                            Problems.AppendLine(StrSubstNo(NoResourceTxt, Entry."Entry No."))
                        else
                            if CheckAuthor and (AuthorFor(SystemCode, Entry."Resource No.") = '') then
                                Problems.AppendLine(StrSubstNo(NoEmailTxt, Entry."Entry No.", Entry."Resource No.", SystemCode))
                            else begin
                                TempToSend := Entry;
                                // A worklog already in Jira stays on the issue it was
                                // sent to; otherwise the task's current key.
                                if (Entry."Jira Worklog ID" = '') or (Entry."Jira Issue Key" = '') then
                                    TempToSend."Jira Issue Key" := JobTask."KVS External Task No.";
                                TempToSend.Insert();
                            end;
                end;
            until Entry.Next() = 0;

        if Problems.Length() > 0 then
            Error(MissingErr, Problems.ToText());
        exit(not TempToSend.IsEmpty());
    end;

    // ------------------------------------------------------------------------
    // Direct to Jira: POST /rest/api/3/issue/{key}/worklog, or PUT .../{id}
    // ------------------------------------------------------------------------

    procedure SendDirect(ExternalSystem: Record "KVS External System"; var TempToSend: Record "KVS Project Time Entry" temporary)
    var
        Entry: Record "KVS Project Time Entry";
        Auth: SecretText;
        WorklogId: Text;
        ErrorText: Text;
        Created: Integer;
        Updated: Integer;
        Failed: Integer;
        WasUpdate: Boolean;
    begin
        Auth := BasicAuth(ExternalSystem);
        DefaultStartTime := 090000T;

        TempToSend.SetCurrentKey("Date", "Project No.", "Project Task No.");
        if TempToSend.FindSet() then
            repeat
                if SendOne(ExternalSystem, Auth, TempToSend, WorklogId, WasUpdate, ErrorText) then begin
                    Entry.Get(TempToSend."Entry No.");
                    Entry."Jira Issue Key" := TempToSend."Jira Issue Key";
                    Entry."Jira Worklog ID" := CopyStr(WorklogId, 1, MaxStrLen(Entry."Jira Worklog ID"));
                    Entry."Jira Sent On" := CurrentDateTime();
                    Entry."Jira Last Error" := '';
                    Entry.Modify();
                    if WasUpdate then
                        Updated += 1
                    else
                        Created += 1;
                end else begin
                    Entry.Get(TempToSend."Entry No.");
                    Entry."Jira Last Error" := CopyStr(ErrorText, 1, MaxStrLen(Entry."Jira Last Error"));
                    Entry.Modify();
                    Failed += 1;
                end;
                // Each worklog is real in Jira as soon as it is sent, so its ID is
                // saved straight away - a later failure must not roll it back.
                Commit();
            until TempToSend.Next() = 0;

        if Failed = 0 then
            Message(SendResultMsg, Created, Updated, Failed)
        else
            Message(SendResultMsg + SendFailedTxt, Created, Updated, Failed);
    end;

    local procedure SendOne(ExternalSystem: Record "KVS External System"; Auth: SecretText; Entry: Record "KVS Project Time Entry"; var WorklogId: Text; var WasUpdate: Boolean; var ErrorText: Text): Boolean
    var
        BaseUrl: Text;
        Body: Text;
        StatusCode: Integer;
        ResponseText: Text;
    begin
        BaseUrl := ExternalSystem."Base URL".TrimEnd('/') + '/rest/api/3/issue/' + Entry."Jira Issue Key" + '/worklog';
        Body := WorklogBody(Entry);
        WasUpdate := false;

        if Entry."Jira Worklog ID" <> '' then begin
            if not Call('PUT', BaseUrl + '/' + Entry."Jira Worklog ID", Auth, Body, StatusCode, ResponseText) then begin
                ErrorText := ResponseText;
                exit(false);
            end;
            if IsSuccess(StatusCode) then begin
                WorklogId := Entry."Jira Worklog ID";
                WasUpdate := true;
                exit(true);
            end;
            // Deleted in Jira since it was sent: create it again.
            if StatusCode <> 404 then begin
                ErrorText := StrSubstNo(HttpErr, StatusCode, ResponseText);
                exit(false);
            end;
        end;

        if not Call('POST', BaseUrl, Auth, Body, StatusCode, ResponseText) then begin
            ErrorText := ResponseText;
            exit(false);
        end;
        if not IsSuccess(StatusCode) then begin
            ErrorText := StrSubstNo(HttpErr, StatusCode, ResponseText);
            exit(false);
        end;
        WorklogId := JsonText(ResponseText, 'id');
        exit(true);
    end;

    local procedure Call(Method: Text; Url: Text; Auth: SecretText; Body: Text; var StatusCode: Integer; var ResponseText: Text): Boolean
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestHeaders: HttpHeaders;
    begin
        Content.WriteFrom(Body);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/json');

        Request.Method := Method;
        Request.SetRequestUri(Url);
        Request.Content := Content;
        Request.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', Auth);
        RequestHeaders.Add('Accept', 'application/json');

        if not Client.Send(Request, Response) then begin
            ResponseText := GetLastErrorText();
            exit(false);
        end;
        StatusCode := Response.HttpStatusCode();
        Response.Content.ReadAs(ResponseText);
        exit(true);
    end;

    local procedure BasicAuth(ExternalSystem: Record "KVS External System"): SecretText
    var
        Base64Convert: Codeunit "Base64 Convert";
        Token: SecretText;
        UserName: SecretText;
    begin
        ExternalSystem.TestField("Base URL");
        ExternalSystem.TestField("User Name");
        if not ExternalSystem.GetSecret(Token) then
            Error(NoSecretErr, ExternalSystem."Code");
        UserName := ExternalSystem."User Name";
        exit(SecretText.SecretStrSubstNo('Basic %1', Base64Convert.ToBase64(SecretText.SecretStrSubstNo('%1:%2', UserName, Token))));
    end;

    local procedure WorklogBody(Entry: Record "KVS Project Time Entry"): Text
    var
        Body: JsonObject;
        Doc: JsonObject;
        Paragraph: JsonObject;
        TextNode: JsonObject;
        DocContent: JsonArray;
        ParagraphContent: JsonArray;
        Result: Text;
    begin
        Body.Add('timeSpentSeconds', Entry."Time To Bill (Mins)" * 60);
        Body.Add('started', Started(Entry));

        // Jira v3 takes the comment as an Atlassian Document Format document.
        TextNode.Add('type', 'text');
        TextNode.Add('text', Comment(Entry));
        ParagraphContent.Add(TextNode);
        Paragraph.Add('type', 'paragraph');
        Paragraph.Add('content', ParagraphContent);
        DocContent.Add(Paragraph);
        Doc.Add('type', 'doc');
        Doc.Add('version', 1);
        Doc.Add('content', DocContent);
        Body.Add('comment', Doc);

        Body.WriteTo(Result);
        exit(Result);
    end;

    /// <summary>
    /// "2026-09-22T08:30:00.000+0000": the local date and start time converted to
    /// UTC, in the exact form Jira accepts (it rejects a trailing Z).
    /// </summary>
    local procedure Started(Entry: Record "KVS Project Time Entry"): Text
    var
        StartTime: Time;
        XmlDateTime: Text;
    begin
        StartTime := Entry."Earliest Start Time";
        if StartTime = 0T then
            StartTime := DefaultStartTime;
        XmlDateTime := Format(CreateDateTime(Entry."Date", StartTime), 0, 9);
        exit(CopyStr(XmlDateTime, 1, 19) + '.000+0000');
    end;

    local procedure IsSuccess(StatusCode: Integer): Boolean
    begin
        exit((StatusCode >= 200) and (StatusCode < 300));
    end;

    local procedure JsonText(Json: Text; KeyName: Text): Text
    var
        JObject: JsonObject;
        JToken: JsonToken;
    begin
        if not JObject.ReadFrom(Json) then
            exit('');
        if not JObject.Get(KeyName, JToken) then
            exit('');
        exit(JToken.AsValue().AsText());
    end;

    // ------------------------------------------------------------------------
    // CSV file
    // ------------------------------------------------------------------------

    procedure DownloadCsv(SystemCode: Code[20]; FromDate: Date; ToDate: Date; var TempToSend: Record "KVS Project Time Entry" temporary)
    var
        Entry: Record "KVS Project Time Entry";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        CRLF: Text[2];
        FileName: Text;
        WrittenCount: Integer;
    begin
        DefaultStartTime := 090000T;
        CRLF[1] := 13;
        CRLF[2] := 10;

        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText('Issue Key,Log Work,Worklog Date,Worklog Comment,Worklog Author' + CRLF);
        TempToSend.SetCurrentKey("Date", "Project No.", "Project Task No.");
        TempToSend.FindSet();
        repeat
            OutStr.WriteText(
                Csv(TempToSend."Jira Issue Key") + ',' +
                Csv(Duration(TempToSend."Time To Bill (Mins)")) + ',' +
                Csv(LocalDateTime(TempToSend)) + ',' +
                Csv(Comment(TempToSend)) + ',' +
                Csv(AuthorFor(SystemCode, TempToSend."Resource No.")) + CRLF);
            WrittenCount += 1;
        until TempToSend.Next() = 0;

        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        FileName := StrSubstNo(FileNameTxt, SystemCode,
            Format(FromDate, 0, '<Year4>-<Month,2>-<Day,2>'), Format(ToDate, 0, '<Year4>-<Month,2>-<Day,2>'),
            Format(Time(), 0, '<Hours24,2><Filler Character,0><Minutes,2>'));
        DownloadFromStream(InStr, '', '', '', FileName);

        if not Confirm(MarkQst, true, WrittenCount) then
            exit;
        TempToSend.FindSet();
        repeat
            Entry.Get(TempToSend."Entry No.");
            Entry."Jira Issue Key" := TempToSend."Jira Issue Key";
            Entry."Jira Sent On" := CurrentDateTime();
            Entry.Modify();
        until TempToSend.Next() = 0;
    end;

    /// <summary>
    /// Clears the Jira details on the given entries so they are sent again as new
    /// worklogs.
    /// </summary>
    procedure ClearExport(var SelectedEntries: Record "KVS Project Time Entry")
    var
        Entry: Record "KVS Project Time Entry";
    begin
        SelectedEntries.SetFilter("Jira Sent On", '<>%1', 0DT);
        if SelectedEntries.IsEmpty() then
            exit;
        if not Confirm(ClearQst, false, SelectedEntries.Count()) then
            exit;
        SelectedEntries.FindSet();
        repeat
            Entry.Get(SelectedEntries."Entry No.");
            Entry."Jira Sent On" := 0DT;
            Entry."Jira Worklog ID" := '';
            Entry."Jira Last Error" := '';
            Entry.Modify();
        until SelectedEntries.Next() = 0;
    end;

    /// <summary>
    /// Who the resource is on this Jira: their External User ID for the connection,
    /// falling back to the Time Saver E-Mail on the resource.
    /// </summary>
    local procedure AuthorFor(SystemCode: Code[20]; ResourceNo: Code[20]): Text
    var
        SystemUser: Record "KVS External System User";
        Resource: Record Resource;
    begin
        if SystemUser.Get(SystemCode, ResourceNo) then
            if SystemUser."External User ID" <> '' then
                exit(SystemUser."External User ID");
        if Resource.Get(ResourceNo) then
            exit(Resource."KVS E-Mail");
        exit('');
    end;

    local procedure Duration(Minutes: Integer): Text
    var
        Hours: Integer;
        Mins: Integer;
    begin
        Hours := Minutes div 60;
        Mins := Minutes mod 60;
        if Hours = 0 then
            exit(Format(Mins) + 'm');
        if Mins = 0 then
            exit(Format(Hours) + 'h');
        exit(Format(Hours) + 'h ' + Format(Mins) + 'm');
    end;

    local procedure LocalDateTime(Entry: Record "KVS Project Time Entry"): Text
    var
        StartTime: Time;
        Ms: BigInteger;
    begin
        StartTime := Entry."Earliest Start Time";
        if StartTime = 0T then
            StartTime := DefaultStartTime;
        Ms := StartTime - 000000T;
        exit(
            Format(Entry."Date", 0, '<Year4>-<Month,2>-<Day,2>') + ' ' +
            Pad2(Ms div 3600000) + ':' + Pad2((Ms div 60000) mod 60) + ':' + Pad2((Ms div 1000) mod 60));
    end;

    local procedure Comment(Entry: Record "KVS Project Time Entry"): Text
    begin
        if Entry."Invoice Description" <> '' then
            exit(Entry."Invoice Description");
        exit(Entry."Work Description");
    end;

    local procedure Pad2(Value: BigInteger): Text
    begin
        if Value < 10 then
            exit('0' + Format(Value));
        exit(Format(Value));
    end;

    local procedure Csv(Value: Text): Text
    var
        LineBreaks: Text[2];
    begin
        LineBreaks[1] := 13;
        LineBreaks[2] := 10;
        Value := ConvertStr(Value, LineBreaks, '  ');
        exit('"' + Value.Replace('"', '""') + '"');
    end;
}
