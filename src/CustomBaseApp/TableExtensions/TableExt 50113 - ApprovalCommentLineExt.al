tableextension 50113 SDGApprovalCommentLineExt extends "Approval Comment Line"
{
    fields
    {
        field(50000; "SDGDocument Type Ext"; Enum "Approval Document Type")
        {
            Caption = 'Document Type Ext';
            DataClassification = SystemMetadata;
        }
    }
}