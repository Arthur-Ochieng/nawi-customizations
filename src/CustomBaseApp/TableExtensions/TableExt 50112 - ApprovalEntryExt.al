// tableextension 50112 SDGApprovalEntryExt extends "Approval Entry"
// {
//     fields
//     {
//         field(50000; "SDGApproval Stage"; Code[20])
//         {
//             DataClassification = SystemMetadata;
//             Caption = 'Approval Stage';
//         }
//         field(50001; "SDGDescription"; Text[250])
//         {
//             DataClassification = CustomerContent;
//             Caption = 'Description';
//         }
//         field(50002; "SDGWorkflow User Group Code"; Code[20])
//         {
//             TableRelation = "Workflow User Group".Code;
//             DataClassification = SystemMetadata;
//             Caption = 'Workflow User Group Code';
//         }
//         field(50003; "SDGDelegated From"; Code[50])
//         {
//             TableRelation = "User Setup";
//             DataClassification = EndUserIdentifiableInformation;
//             Caption = 'Delegated From';
//         }
//         field(50004; "SDGPosting Date"; Date)
//         {
//             DataClassification = SystemMetadata;
//             Caption = 'Posting Date';
//         }
//     }
// }
