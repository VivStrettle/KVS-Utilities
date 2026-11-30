# Time Saver

Timesheet consolidation engine: source time entries in, grouped journal lines out, posted
entries to multiple destinations. Design doc lives in the Timesheet Automation project.

## Object ID allocation

| Block | Object type | Used |
| --- | --- | --- |
| 70000-70019 | Tables | 70000-70011 |
| 70000-70019 | Table extensions | 70000-70002 |
| 70000-70019 | Page extensions | 70000-70006 |
| 70100-70119 | Enums | 70100, 70102-70111 |
| 70200-70259 | Pages | 70200-70215 |
| 70300-70319 | Codeunits | 70300-70308 |
| 70400-70419 | Reports | 70400-70402 |
| 70000 | Permission sets | 70000 |

## Objects

| ID | Object | Purpose |
| --- | --- | --- |
| Table 70000 | KVS Time Entry | Source entries, read-only, permanent; the drill-down behind everything |
| Table 70001 | KVS Project Time Jnl. Line | The editable layer; cleared on posting |
| Table 70002 | KVS Project Time Entry | Posted; what every output reads |
| Table 70003 | KVS Time Saver Setup | Week start, week numbering, day boundary, defaults |
| Table 70004 | KVS Time Grouping Rule | Which levels form the grouping key |
| Table 70005 | KVS Time Source Mapping | Source value to BC code |
| Table 70006 | KVS Project Time Jnl. Batch | Journal batches |
| Table 70007 | KVS Source Level Mapping | What each source level means |
| TableExt 70000 | KVS Job Hours per Day | Hours per day and external project code against the project |
| TableExt 70001 | KVS Job Task External | External task no. against the project task |
| PageExt 70000 | KVS Job Card | Shows external project code and hours per day |
| PageExt 70001-70003 | KVS Job Task Lines Subform / Lines / Card | Shows external task no. |
| Codeunit 70300 | KVS Create Time Jnl. Lines | Grouping routine and default rules |
| Codeunit 70301 | KVS Import Time Excel | Imports the Time Entries tab of the ClickUp export |
| Codeunit 70302 | KVS Resolve Time Target | Value mapping first, then the source value as the BC code |
| Codeunit 70303 | KVS Create Missing Proj. Tasks | Creates project tasks from budget codes on time entries (getting-started scaffolding) |
| Codeunit 70306 | KVS FreeAgent Export | Posted entries to the review workbook layout freeagent_push.py reads |
| Codeunit 70307 | KVS FreeAgent Import Results | Reads the pushed workbook back; records timeslip ID or error per entry |
| Codeunit 70308 | KVS Jira Export | Jira worklogs from posted entries: direct REST (POST/PUT, ID kept) or CSV |
| Report 70402 | KVS Export Time to FreeAgent | Date range, project filter, Open/Sent/All; downloads the push-tool workbook |
| Report 70401 | KVS Send Time to Jira | Connection, date range, Open/Sent/All, send directly or CSV |
| TableExt 70002 | KVS Resource E-Mail | Time Saver E-Mail on Resource (Jira worklog author) |
| PageExt 70005 | KVS Resource Card | Shows Time Saver E-Mail |
| PageExt 70006 | KVS Job List | Project Time Entries action (also on the Job Card via 70000) |
| Codeunit 70305 | KVS Post Time Jnl. | Posts a batch's Complete lines to project time entries and closes their source entries |
| Codeunit 70304 | KVS Merge Time Jnl. Lines | Merges selected journal lines into the first; date, resource, project, task, work type, billable must match |
| Report 70400 | KVS Create Time Jnl. Lines | Batch and date range request page |
| Page 70200 | KVS Time Entries | Source entries, read-only |
| Page 70201 | KVS Project Time Journal | The working surface |
| Page 70202 | KVS Time Saver Setup | Setup card |
| Page 70203 | KVS Time Grouping Rules | Grouping key configuration |
| Page 70204 | KVS Time Source Mappings | Value mapping |
| Page 70205 | KVS Time Entry API | Ingestion endpoint |
| Page 70206 | KVS Project Time Jnl. Batches | Batch list |
| Page 70207 | KVS Source Level Mappings | Level mapping |
| Page 70208 | KVS Project Time Entries | Posted entries |
| Page 70209 | KVS Time Saver RC | Menu-only role centre; launch page |
| Page 70210 | KVS Time Jnl. Line FactBox | Full descriptions and key fields for the selected journal line |
| Page 70211 | KVS Time Saver Activities | Cues: open time entries, journal lines, hours waiting to post, posted hours to bill |
| Table 70009 | KVS External System | One row per connection (FreeAgent, each client's Jira/Smartsheet); secret in IsolatedStorage |
| Table 70011 | KVS Project Time Register | One line per posting run: entries, batch, totals, who and when |
| Page 70215 | KVS Project Time Registers | Register list; drills to the run's entries |
| Table 70010 | KVS External System User | Who a resource is in each system (e.g. Jira login e-mail) |
| Page 70214 | KVS External System Users | Per-system user IDs |
| Page 70212 | KVS External Systems | Connection list with Set / Clear Secret |
| Page 70213 | KVS External System Secret | Masked dialog for entering a secret |
| Table 70008 | KVS Time Saver Cue | Single record carrying the cue FlowFields |
| PageExt 70004 | KVS Job Project Manager RC | Adds the Time Saver cues and menu to the Project Manager role centre |
| Profile | KVS TIME SAVER | Profile using the Time Saver role centre |

## Entry types

Every entry carries an Entry Type: Time, Expense or Mileage. Time is value 0, so an entry
that says nothing is time, which is what everything currently is.

Expenses and mileage are imported and held, but Create Lines filters to Time - they have
nowhere to go until their own fields exist. They stay unprocessed and visible rather than
producing meaningless lines.

Entry Type is always part of the grouping key, before any rule is read. Grouping a mileage
claim in with an afternoon's consultancy is not a level of detail, it is nonsense.

Still to add for expenses: a source expense type table mapped to a G/L account, and an
amount on the entry and the line.

## The source levels

The time entry stores the source's own containers under the source's own names - Space,
Folder, List, Project Code, Budget Code, Task, Category, User - and takes no view on what they mean.

## The two mappings

**Level mapping** (table 70007) says what each level means: Space to Customer here, List
to Project there. This varies by connection, not by source system, because one Jira site
uses a Space per customer and the next uses one per project.

**Value mapping** (table 70005) says what each value becomes: which List is which project
code. One row per value, which is what the preparation spreadsheet has been holding. A row
can also be marked Exclude, which is how a folder of internal work stays out of the journal.

Work Item is the exception: a level mapped to Work Item is carried through as written,
never resolved to a code, because nothing hangs off it. Analysis mode does the reporting.

## Grouping

Grouping rules pick which levels form the key. They set the level of detail and nothing
else - putting Source List in the key says nothing about what a List is.

Default key: date, project code, budget code, category (work type), billable. Space,
folder, list, task and user are listed but excluded. Budget code is never unique on its
own - BC-001 is a different budget on each project - so it is always keyed with the
project code.

## Durations

Both arrive from the source. Whichever is missing is calculated from the other on import.
Journal lines sum **minutes**, never the decimal, so grouped totals carry no rounding, and
show hours and minutes beside the decimal.

## First run

1. Open Time Saver Setup. The record is created on first open.
2. Insert Default Grouping Rules.
3. Fill in the level mapping for ClickUp, then the value mapping.
4. Point the ClickUp script at the ingestion API.

## To verify on first compile

- `Job."Bill-to Customer No."` and `"Job Task".Description` are used; confirm against symbols.
- Promoted action syntax may raise a deprecation warning on runtime 17.
- `Enum.Ordinals()` is used to walk the source levels in the exclude check.

## Not built yet

Split, reopening posted entries, and every output. The ClickUp script still needs changing to POST
to the API instead of writing a spreadsheet.
