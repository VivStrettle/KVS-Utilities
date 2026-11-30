tableextension 70002 "KVS Resource E-Mail" extends Resource
{
    fields
    {
        field(70000; "KVS E-Mail"; Text[80])
        {
            Caption = 'Time Saver E-Mail';
            DataClassification = EndUserIdentifiableInformation;
            ExtendedDatatype = EMail;
            ToolTip = 'Specifies the e-mail address that identifies this person in the systems time is sent to, such as the Jira worklog author.';
        }
    }
}
