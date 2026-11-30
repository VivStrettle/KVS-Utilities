table 70001 "KVS Project Time Jnl. Line"
{
    Caption = 'KVS Project Time Jnl. Line';
    DataClassification = CustomerContent;

    // The editable layer. One line per grouping key, holding one or many time entries.
    // Posting creates a KVS Project Time Entry and clears the line.

    fields
    {
        field(1; "Batch Name"; Code[10])
        {
            Caption = 'Batch Name';
            NotBlank = true;
            TableRelation = "KVS Project Time Jnl. Batch";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            Editable = false;
            // Assigned per batch in tens of thousands, as BC journals do.
        }

        field(3; "Entry Type"; Enum "KVS Entry Type")
        {
            Caption = 'Entry Type';
            Editable = false;
        }

        field(10; "Resource No."; Code[20])
        {
            Caption = 'Resource No.';
            TableRelation = Resource;
            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Resource No.");
            end;
        }
        field(11; "Date"; Date)
        {
            Caption = 'Date';

            trigger OnValidate()
            begin
                MarkReviewing();
                UpdateWeekFields();
            end;
        }
        field(12; "Week Start Date"; Date)
        {
            Caption = 'Week Start Date';
            Editable = false;
        }
        field(13; "Week No."; Integer)
        {
            Caption = 'Week No.';
            Editable = false;
        }

        field(20; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Customer No.");
            end;
        }
        field(21; "Project No."; Code[20])
        {
            Caption = 'Project No.';
            TableRelation = Job;
            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Project No.");
            end;
        }
        field(22; "Project Task No."; Code[20])
        {
            Caption = 'Project Task No.';
            TableRelation = "Job Task"."Job Task No." where("Job No." = field("Project No."));
            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Project Task No.");
            end;
        }
        field(23; "Work Type Code"; Code[10])
        {
            Caption = 'Work Type Code';
            TableRelation = "Work Type";
            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Work Type Code");
            end;
        }
        field(24; "Work Item"; Text[100])
        {
            Caption = 'Work Item';
            // Descriptive, not a level: nothing hangs off it, so it is free text and
            // analysis mode does the reporting.

            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Work Item");
            end;
        }
        field(25; "Task Type"; Code[20])
        {
            Caption = 'Task Type';

            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Task Type");
            end;
        }
        field(26; "Project Stage"; Code[20])
        {
            Caption = 'Project Stage';

            trigger OnValidate()
            begin
                MarkReviewingIfReplacing(xRec."Project Stage");
            end;
        }

        field(30; "Time Spent (Mins)"; Integer)
        {
            Caption = 'Time Spent (Mins)';
            Editable = false;
            // Totals are summed here, never on the decimal.
        }
        field(31; "Time Spent (Hrs)"; Decimal)
        {
            Caption = 'Time Spent (Hrs)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(32; "Time Spent (Days)"; Decimal)
        {
            Caption = 'Time Spent (Days)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(33; "Time To Bill (Mins)"; Integer)
        {
            Caption = 'Time To Bill (Mins)';
            MinValue = 0;

            trigger OnValidate()
            begin
                if ("Time To Bill (Mins)" <> 0) and not Billable then
                    Error(NotBillableErr);
                MarkReviewing();
                "Time To Bill (Hrs)" := Round("Time To Bill (Mins)" / 60, 0.01);
                UpdateTimeToBillDays();
            end;
        }
        field(34; "Time To Bill (Hrs)"; Decimal)
        {
            Caption = 'Time To Bill (Hrs)';
            DecimalPlaces = 0 : 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                if ("Time To Bill (Hrs)" <> 0) and not Billable then
                    Error(NotBillableErr);
                MarkReviewing();
                "Time To Bill (Mins)" := Round("Time To Bill (Hrs)" * 60, 1);
                UpdateTimeToBillDays();
            end;
        }
        field(35; "Time To Bill (Days)"; Decimal)
        {
            Caption = 'Time To Bill (Days)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }

        field(40; Billable; Boolean)
        {
            Caption = 'Billable';

            trigger OnValidate()
            begin
                // Not billable means nothing to bill; made billable, it starts from
                // the time spent.
                if Billable = xRec.Billable then
                    exit;
                MarkReviewing();
                if Billable then
                    Validate("Time To Bill (Mins)", "Time Spent (Mins)")
                else
                    Validate("Time To Bill (Mins)", 0);
            end;
        }
        field(41; "Work Description"; Text[250])
        {
            Caption = 'Work Description';

            trigger OnValidate()
            begin
                // Once edited by hand, the text is whatever the user made it.
                "Work Desc. Truncated" := false;
                MarkReviewing();
            end;
        }
        field(42; "Invoice Description"; Text[250])
        {
            Caption = 'Invoice Description';

            trigger OnValidate()
            begin
                MarkReviewing();
            end;
        }
        field(43; "Earliest Start Time"; Time)
        {
            Caption = 'Earliest Start Time';
            Editable = false;
        }
        field(44; "Work Desc. Truncated"; Boolean)
        {
            Caption = 'Work Desc. Truncated';
            Editable = false;
            // Set when the combined source descriptions did not fit.
        }
        field(45; "Review Status"; Enum "KVS Jnl. Review Status")
        {
            Caption = 'Review Status';
            // Only Complete lines post. A line can only be Complete when it has
            // everything posting needs; any edit moves it to Reviewing.

            trigger OnValidate()
            var
                Reason: Text;
            begin
                if "Review Status" = "Review Status"::Complete then
                    if not CanComplete(Reason) then
                        Error(CannotCompleteErr, "Line No.", Reason);
            end;
        }

        field(50; "Source Entry Count"; Integer)
        {
            Caption = 'Source Entry Count';
            FieldClass = FlowField;
            // Closed entries keep their journal link as history, and line numbers are
            // reissued once a batch has been posted and emptied - so without this the
            // count picks up a previous posting's entries on the same batch and line.
            CalcFormula = count("KVS Time Entry" where("Jnl. Batch Name" = field("Batch Name"),
                                                       "Jnl. Line No." = field("Line No."),
                                                       Closed = const(false)));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Batch Name", "Line No.")
        {
            Clustered = true;
        }
        key(Sorting; "Batch Name", "Date", "Project No.", "Project Task No.")
        {
        }
        key(Project; "Project No.", "Date")
        {
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Date", "Project No.", "Work Item", "Invoice Description")
        {
        }
    }

    trigger OnDelete()
    var
        TimeEntry: Record "KVS Time Entry";
        Released: Record "KVS Time Entry";
    begin
        // Only untouched lines can be deleted, so clearing Open lines and running
        // Create Lines again never throws away work. Merge and posting remove lines
        // with Delete(false) after dealing with their entries themselves.
        if "Review Status" <> "Review Status"::Open then
            Error(CannotDeleteErr, "Line No.", "Review Status");

        // Deleting a line hands its time entries back, so they can be refreshed from
        // the source and grouped again. Posting must close its entries before it
        // clears the line; closed entries are never released.
        TimeEntry.SetCurrentKey("Jnl. Batch Name", "Jnl. Line No.");
        TimeEntry.SetRange("Jnl. Batch Name", "Batch Name");
        TimeEntry.SetRange("Jnl. Line No.", "Line No.");
        TimeEntry.SetRange(Closed, false);
        if TimeEntry.FindSet() then
            repeat
                Released := TimeEntry;
                Released."Jnl. Batch Name" := '';
                Released."Jnl. Line No." := 0;
                Released.Modify();
            until TimeEntry.Next() = 0;
    end;

    /// <summary>
    /// True when the line has everything posting needs. Reason says what is missing.
    /// </summary>
    procedure CanComplete(var Reason: Text): Boolean
    begin
        Reason := '';
        if "Date" = 0D then
            Reason := FieldCaption("Date")
        else
            if "Resource No." = '' then
                Reason := FieldCaption("Resource No.")
            else
                if "Project No." = '' then
                    Reason := FieldCaption("Project No.")
                else
                    if "Project Task No." = '' then
                        Reason := FieldCaption("Project Task No.")
                    else
                        if "Work Type Code" = '' then
                            Reason := FieldCaption("Work Type Code");
        if Reason <> '' then begin
            Reason := StrSubstNo(BlankFieldTxt, Reason);
            exit(false);
        end;
        if Billable and ("Time To Bill (Mins)" = 0) then begin
            Reason := NoTimeToBillTxt;
            exit(false);
        end;
        exit(true);
    end;

    /// <summary>
    /// Marks the line Complete if it can be; otherwise leaves it and returns the reason.
    /// </summary>
    procedure TryMarkComplete(var Reason: Text): Boolean
    begin
        if "Review Status" = "Review Status"::Complete then
            exit(true);
        if not CanComplete(Reason) then
            exit(false);
        "Review Status" := "Review Status"::Complete;
        Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Any edit means the line is no longer exactly as generated: Open and Complete
    /// both move to Reviewing. Reviewing lines cannot be deleted, so the work on
    /// them is safe when Open lines are cleared out and recreated.
    /// </summary>
    /// <summary>
    /// Filling in a missing code is completing the line, not changing what is billed,
    /// so it leaves the status alone. Replacing a code that was already there is a
    /// change, and marks the line Reviewing.
    /// </summary>
    local procedure MarkReviewingIfReplacing(OldValue: Text)
    begin
        if OldValue <> '' then
            MarkReviewing();
    end;

    local procedure MarkReviewing()
    begin
        "Review Status" := "Review Status"::Reviewing;
    end;

    /// <summary>
    /// Sets Time To Bill from what was typed: 1:30 as hours and minutes, or 1.5 as
    /// decimal hours.
    /// </summary>
    procedure SetTimeToBillFromText(Value: Text)
    var
        Hours: Integer;
        Minutes: Integer;
        DecimalHours: Decimal;
        ColonPos: Integer;
    begin
        Value := DelChr(Value, '<>', ' ');
        if Value = '' then begin
            Validate("Time To Bill (Mins)", 0);
            exit;
        end;
        ColonPos := StrPos(Value, ':');
        if ColonPos = 0 then begin
            if not Evaluate(DecimalHours, Value) then
                Error(TimeToBillErr, Value);
            Validate("Time To Bill (Hrs)", DecimalHours);
            exit;
        end;
        if not Evaluate(Hours, CopyStr(Value, 1, ColonPos - 1)) then
            Error(TimeToBillErr, Value);
        if not Evaluate(Minutes, CopyStr(Value, ColonPos + 1)) then
            Error(TimeToBillErr, Value);
        if (Minutes < 0) or (Minutes > 59) or (Hours < 0) then
            Error(TimeToBillErr, Value);
        Validate("Time To Bill (Mins)", Hours * 60 + Minutes);
    end;

    /// <summary>
    /// Recalculates Time Spent hours and days from Time Spent (Mins), after the
    /// minutes have been changed in code - by a merge, for instance.
    /// </summary>
    procedure RecalcTimeSpent()
    var
        PerDay: Decimal;
    begin
        "Time Spent (Hrs)" := Round("Time Spent (Mins)" / 60, 0.01);
        PerDay := HoursPerDay();
        if PerDay > 0 then
            "Time Spent (Days)" := Round("Time Spent (Hrs)" / PerDay, 0.01)
        else
            "Time Spent (Days)" := 0;
    end;

    /// <summary>
    /// Keeps Time To Bill (Days) in step with an edited Time To Bill.
    /// </summary>
    local procedure UpdateTimeToBillDays()
    var
        PerDay: Decimal;
    begin
        PerDay := HoursPerDay();
        if PerDay > 0 then
            "Time To Bill (Days)" := Round("Time To Bill (Hrs)" / PerDay, 0.01)
        else
            "Time To Bill (Days)" := 0;
    end;

    /// <summary>
    /// The project's hours per day, or the setup default - the same rule Create
    /// Lines uses.
    /// </summary>
    local procedure HoursPerDay() PerDay: Decimal
    var
        Job: Record Job;
        Setup: Record "KVS Time Saver Setup";
    begin
        if "Project No." <> '' then
            if Job.Get("Project No.") then
                PerDay := Job."KVS Hours per Day";
        if PerDay <= 0 then
            if Setup.Get() then
                PerDay := Setup."Default Hours per Day";
    end;

    /// <summary>
    /// Week Start Date and Week No. from Date, using the week start day and numbering
    /// convention in Time Saver Setup. Called by Create Lines and whenever Date changes.
    /// </summary>
    procedure UpdateWeekFields()
    var
        Setup: Record "KVS Time Saver Setup";
        StartDayNo: Integer;
        DayOffset: Integer;
    begin
        if "Date" = 0D then begin
            "Week Start Date" := 0D;
            "Week No." := 0;
            exit;
        end;
        if not Setup.Get() then
            Setup.Init();

        // Date2DWY(d, 1) numbers Monday as 1; the enum uses the same numbering.
        StartDayNo := Setup."Week Start Day".AsInteger();
        if StartDayNo = 0 then
            StartDayNo := 1;
        DayOffset := (Date2DWY("Date", 1) - StartDayNo + 7) mod 7;
        "Week Start Date" := "Date" - DayOffset;

        case Setup."Week No. Convention" of
            Setup."Week No. Convention"::"ISO 8601":
                "Week No." := Date2DWY("Date", 2);
            Setup."Week No. Convention"::"Week Start Day":
                // The ISO week of the week's fourth day. With a Monday start that is
                // the Thursday, so it matches ISO exactly.
                "Week No." := Date2DWY("Week Start Date" + 3, 2);
        end;
    end;

    /// <summary>
    /// The day name for Date, for display. Not stored - it always follows Date.
    /// </summary>
    procedure WeekdayName(): Text
    begin
        if "Date" = 0D then
            exit('');
        exit(Format("Date", 0, '<Weekday Text>'));
    end;

    procedure TimeSpentHHMM(): Text
    begin
        exit(MinutesToHHMM("Time Spent (Mins)"));
    end;

    procedure TimeToBillHHMM(): Text
    begin
        exit(MinutesToHHMM("Time To Bill (Mins)"));
    end;

    local procedure MinutesToHHMM(Minutes: Integer): Text
    var
        MinutesPart: Text;
    begin
        MinutesPart := Format(Minutes mod 60);
        if StrLen(MinutesPart) = 1 then
            MinutesPart := '0' + MinutesPart;
        exit(StrSubstNo(HHMMTok, Minutes div 60, MinutesPart));
    end;

    var
        HHMMTok: Label '%1:%2', Comment = '%1 = whole hours, %2 = remaining minutes', Locked = true;
        CannotDeleteErr: Label 'Line %1 is %2 and cannot be deleted. Only Open lines - untouched since Create Lines - can be deleted. Reopen it first if you really want to discard it.', Comment = '%1 = line no., %2 = review status';
        CannotCompleteErr: Label 'Line %1 cannot be marked Complete: %2.', Comment = '%1 = line no., %2 = what is missing';
        BlankFieldTxt: Label '%1 is blank', Comment = '%1 = field caption';
        NoTimeToBillTxt: Label 'it is billable but has no time to bill';
        NotBillableErr: Label 'This line is not billable, so it has no time to bill. Tick Billable first.';
        TimeToBillErr: Label '"%1" is not a time. Enter hours and minutes, such as 1:30, or decimal hours, such as 1.5.', Comment = '%1 = what was typed';
}
