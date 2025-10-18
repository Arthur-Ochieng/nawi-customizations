table 50101 "SDGPayroll Details Summary"
{
    DataClassification = ToBeClassified;
    Caption = 'Payroll Details Summary';

    fields
    {
        field(1; "MyField"; Integer)
        {
            Caption = 'MyField';
            DataClassification = ToBeClassified;
        }

    }

    keys
    {
        key(PK; "MyField")
        {
            Clustered = true;
        }
    }

}