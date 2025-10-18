// table 50100 "SDGApproval Stages"
// {
//     DataClassification = CustomerContent;

//     fields
//     {
//         field(1; "Workflow User Group Code"; Code[20])
//         {
//             DataClassification = SystemMetadata;
//             TableRelation = "Workflow User Group";
//         }
//         field(2; "Approval Stage"; Code[20])
//         {
//             DataClassification = SystemMetadata;
//         }
//         field(4; "Approval Stage Name"; Text[100])
//         {
//             DataClassification = CustomerContent;
//         }
//         field(6; "Minimum Approvers"; Integer)
//         {
//             DataClassification = SystemMetadata;
//         }
//     }

//     keys
//     {
//         key(Key1; "Workflow User Group Code", "Approval Stage")
//         {
//             Clustered = true;
//         }
//     }

//     fieldgroups
//     {
//     }
// }

