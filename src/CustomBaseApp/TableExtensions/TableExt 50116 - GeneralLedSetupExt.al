tableextension 50116 "SDG General Ledger Setup" extends "General Ledger Setup"
{
    fields
    {
        field(50117; "SDGDefault Budget Name"; Code[20])
        {
            DataClassification = AccountData;
            Caption = 'Budget Name';
            TableRelation = "G/L Budget Name";
        }
    }

}