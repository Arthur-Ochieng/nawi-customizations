tableextension 50118 "SDGBank Acc Reconciliation Ext" extends "Bank Acc. Reconciliation"
{
    fields
    {
        field(50100; "SDGApproval Status"; Enum "Approval Status")
        {
            Caption = 'Approval Status';
            DataClassification = SystemMetadata;
        }
    }

    trigger OnAfterInsert()
    begin
        Rec."SDGApproval Status" := Rec."SDGApproval Status"::Open;
    end;

}