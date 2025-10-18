tableextension 50114 "Payroll Settings Ext" extends "SDGPayroll Settings"
{
    fields
    {
        field(50100; "SDGApproval Status"; Enum "Approval Status")
        {
            Caption = 'Status';
        }
        field(50101; "SDGPayroll Nos"; Code[20])
        {
            DataClassification = SystemMetadata;
            Caption = 'Payroll Nos';
            TableRelation = "No. Series";
        }
        field(50102; "SDGJournal Template Name"; code[30])
        {
            DataClassification = CustomerContent;
            Caption = 'Journal Template Name';
            TableRelation = "Gen. Journal Template";
            AllowInCustomizations = Never;
        }
    }

}