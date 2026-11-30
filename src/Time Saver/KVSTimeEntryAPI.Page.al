page 70205 "KVS Time Entry API"
{
    Caption = 'Time Entry API';
    PageType = API;
    APIPublisher = 'kvs';
    APIGroup = 'timesaver';
    APIVersion = 'v1.0';
    EntityName = 'timeEntry';
    EntitySetName = 'timeEntries';
    SourceTable = "KVS Time Entry";
    DelayedInsert = true;
    ODataKeyFields = SystemId;
    Editable = true;
    DeleteAllowed = true;
    //ExtensibleAPI = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field(systemId; Rec.SystemId)
                {
                    Caption = 'System Id';
                    Editable = false;
                }
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                    Editable = false;
                }
                field(sourceType; Rec."Source Type")
                {
                    Caption = 'Source Type';
                }
                field(entryType; Rec."Entry Type")
                {
                    Caption = 'Entry Type';
                }
                field(sourceEntryId; Rec."Source Entry ID")
                {
                    Caption = 'Source Entry Id';
                }
                field(entryDate; Rec."Date")
                {
                    Caption = 'Date';
                }
                field(startTime; Rec."Start Time")
                {
                    Caption = 'Start Time';
                }
                field(endTime; Rec."End Time")
                {
                    Caption = 'End Time';
                }
                field(durationHours; Rec."Duration (Hrs)")
                {
                    Caption = 'Duration Hours';
                }
                field(durationMinutes; Rec."Duration (Mins)")
                {
                    Caption = 'Duration Minutes';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(sourceSpace; Rec."Source Space")
                {
                    Caption = 'Source Space';
                }
                field(sourceFolder; Rec."Source Folder")
                {
                    Caption = 'Source Folder';
                }
                field(sourceList; Rec."Source List")
                {
                    Caption = 'Source List';
                }
                field(sourceTask; Rec."Source Task")
                {
                    Caption = 'Source Task';
                }
                field(sourceCategory; Rec."Source Category")
                {
                    Caption = 'Source Category';
                }
                field(sourceProjectCode; Rec."Source Project Code")
                {
                    Caption = 'Source Project Code';
                }
                field(sourceBudgetCode; Rec."Source Budget Code")
                {
                    Caption = 'Source Budget Code';
                }
                field(sourceBudgetName; Rec."Source Budget Name")
                {
                    Caption = 'Source Budget Name';
                }
                field(billable; Rec.Billable)
                {
                    Caption = 'Billable';
                }
                field(sourceUser; Rec."Source User")
                {
                    Caption = 'Source User';
                }
                field(importBatchId; Rec."Import Batch ID")
                {
                    Caption = 'Import Batch Id';
                }
                field(journalBatchName; Rec."Jnl. Batch Name")
                {
                    Caption = 'Journal Batch Name';
                    Editable = false;
                }
                field(journalLineNo; Rec."Jnl. Line No.")
                {
                    Caption = 'Journal Line No.';
                    Editable = false;
                }
                field(projectTimeEntryNo; Rec."Project Time Entry No.")
                {
                    Caption = 'Project Time Entry No.';
                    Editable = false;
                }
                field(closed; Rec.Closed)
                {
                    Caption = 'Closed';
                    Editable = false;
                }
                field(importedOn; Rec."Imported On")
                {
                    Caption = 'Imported On';
                    Editable = false;
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Existing: Record "KVS Time Entry";
    begin
        // Re-import has to be safe to run. An entry that has not been grouped yet is
        // refreshed from the source, so a description corrected in ClickUp arrives.
        // One that has already been grouped is left alone, because the journal line
        // was built from it and may since have been edited by hand.
        if Rec."Source Entry ID" <> '' then begin
            Existing.SetRange("Source Type", Rec."Source Type");
            Existing.SetRange("Source Entry ID", Rec."Source Entry ID");
            if Existing.FindFirst() then begin
                if Existing.CanRefreshFromSource() then begin
                    Existing.TransferSourceFields(Rec);
                    Existing."Imported On" := CurrentDateTime();
                    Existing.Modify(true);
                end;
                exit(false);
            end;
        end;

        Rec.BalanceDuration();
        Rec."Imported On" := CurrentDateTime();
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        // An entry already grouped into a journal line cannot be withdrawn from under it.
        if Rec.Closed then
            Error(PostedErr, Rec."Entry No.", Rec."Project Time Entry No.");
        if Rec."Jnl. Line No." <> 0 then
            Error(ConsumedErr, Rec."Entry No.", Rec."Jnl. Line No.");
        exit(true);
    end;

    var
        PostedErr: Label 'Time entry %1 has already been posted to project time entry %2 and cannot be deleted.', Comment = '%1 = entry number, %2 = posted entry number';
        ConsumedErr: Label 'Time entry %1 has already been grouped into journal line %2 and cannot be deleted.', Comment = '%1 = entry number, %2 = journal line number';
}
