tableextension 50115 "SDGPayroll Master Ext" extends "SDGPayroll Master"
{
    fields
    {
        modify("Standard Relief")
        {
            Caption = 'Personal Relief';
        }
        field(50100; "SDGPension Emmployer"; Decimal)
        {
            DataClassification = SystemMetadata;
            Caption = 'Pension Employer';
        }
        field(50101; "SDGPension Employee"; Decimal)
        {
            DataClassification = SystemMetadata;
            Caption = 'Pension Employee';
        }
    }

}