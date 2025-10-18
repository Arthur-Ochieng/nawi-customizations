// codeunit 50100 "SDGWorkflowEventHandlingCUExt"
// {
//     var
//         WorkflowEvent, WorkflowEventHandling : Codeunit "Workflow Event Handling";
//         WorkflowManagement: Codeunit "Workflow Management";
//         PaySetSendForApprovalDescTxt: Label 'An approval for payroll settings is requested';
//         PaySetCancelApprovalDescTxt: Label 'An approval for payroll settings is cancelled';
//         PaySetReleasedEventDescTxt: Label 'Approval of payroll settings is released';
//         PayrollBatchSendForApprovalDescTxt: Label 'An approval for payroll batch is requested';
//         PayrollBatchCancelApprovalDescTxt: Label 'An approval for payroll batch is cancelled';
//         PayrollBatchReleasedEventDescTxt: Label 'Approval of payroll batch is released';
//         BankReconSendForApprovalDescTxt: Label 'An approval for bank reconciliation is requested';
//         BankReconCancelApprovalDescTxt: Label 'An approval for bank reconciliation is cancelled';
//         BankReconReleasedEventDescTxt: Label 'Approval of bank reconciliation is released';

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', false, false)]
//     local procedure OnAddWorkflowEventsToLibrary()
//     begin
//         // Payroll Settings
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnSendPaySetForApprovalCode, Database::"SDGPayroll Settings", PaySetSendForApprovalDescTxt, 0, false);
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnCancelPaySetRequestCode, Database::"SDGPayroll Settings", PaySetCancelApprovalDescTxt, 0, false);
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnAfterReleasePaySetCode, Database::"SDGPayroll Settings", PaySetReleasedEventDescTxt, 0, false);
//         // Payroll Batch Processing
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnSendPayrollBatchForApprovalCode, Database::"SDGPayroll Batch", PayrollBatchSendForApprovalDescTxt, 0, false);
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnCancelPayrollBatchRequestCode, Database::"SDGPayroll Batch", PayrollBatchCancelApprovalDescTxt, 0, false);
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnAfterReleasePayrollBatchCode, Database::"SDGPayroll Batch", PayrollBatchReleasedEventDescTxt, 0, false);
//         // Bank Reconciliation
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnSendBankReconForApprovalCode, Database::"Bank Acc. Reconciliation", BankReconSendForApprovalDescTxt, 0, false);
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnCancelBankReconRequestCode, Database::"Bank Acc. Reconciliation", BankReconCancelApprovalDescTxt, 0, false);
//         WorkflowEvent.AddEventToLibrary(RunworkflowOnAfterReleaseBankReconCode, Database::"Bank Acc. Reconciliation", BankReconReleasedEventDescTxt, 0, false);
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventPredecessorsToLibrary', '', false, false)]
//     local procedure AddEventPredecessors(EventFunctionName: Code[128])
//     begin
//         case EventFunctionName of
//             RunworkflowOnCancelBankReconRequestCode:
//                 WorkflowEventHandling.AddEventPredecessor(RunworkflowOnCancelBankReconRequestCode, RunworkflowOnSendBankReconForApprovalCode);
//             WorkflowEventHandling.RunWorkflowOnApproveApprovalRequestCode:
//                 begin
//                     WorkflowEventHandling.AddEventPredecessor(WorkflowEventHandling.RunWorkflowOnApproveApprovalRequestCode, RunworkflowOnSendBankReconForApprovalCode);
//                 end;
//             WorkflowEventHandling.RunWorkflowOnRejectApprovalRequestCode:
//                 begin
//                     WorkflowEventHandling.AddEventPredecessor(WorkflowEventHandling.RunWorkflowOnRejectApprovalRequestCode, RunworkflowOnSendBankReconForApprovalCode);
//                 end;
//             WorkflowEventHandling.RunWorkflowOnDelegateApprovalRequestCode:
//                 begin
//                     WorkflowEventHandling.AddEventPredecessor(WorkflowEventHandling.RunWorkflowOnDelegateApprovalRequestCode, RunworkflowOnSendBankReconForApprovalCode);
//                 end;
//         end;
//     end;


//     // Payroll Settings
//     [EventSubscriber(ObjectType::Codeunit, CodeUnit::SDGApprovalMgtCuExtension, 'OnSendPaySetForApproval', '', false, false)]
//     procedure RunworkflowOnSendPayrollSetForApproval(var PaySet: Record "SDGPayroll Settings")
//     begin
//         WorkflowManagement.HandleEvent(RunworkflowOnSendPaySetForApprovalCode, PaySet);
//     end;

//     [EventSubscriber(ObjectType::Codeunit, CodeUnit::SDGApprovalMgtCuExtension, 'OnCancelPaySetForApproval', '', false, false)]
//     procedure RunworkflowOnCancelPayrollSetRequest(var PaySet: Record "SDGPayroll Settings")
//     var
//         PaySetRec: Record "SDGPayroll Settings";
//     begin
//         WorkflowManagement.HandleEvent(RunworkflowOnCancelPaySetRequestCode, PaySet);
//         PaySetRec.Reset();
//         PaySetRec.SetRange("Code", PaySet."Code");
//         if PaySetRec.FindFirst() then begin
//             PaySetRec."SDGApproval Status" := PaySetRec."SDGApproval Status"::Open;
//             PaySetRec.Modify();
//         end
//     end;

//     procedure RunworkflowOnSendPaySetForApprovalCode(): Code[128]
//     begin
//         exit(Uppercase('RunworkflowOnSendPaySetForApproval'))
//     end;

//     procedure RunworkflowOnCancelPaySetRequestCode(): Code[128]
//     begin
//         EXIT(Uppercase('RunworkflowOnCancelPaySetRequest'));
//     end;

//     procedure RunworkflowOnAfterReleasePaySetCode(): Code[128]
//     begin
//         Exit(Uppercase('RunworkflowOnAfterReleasePaySetCode'));
//     end;

//     // Payroll Batch Processing
//     [EventSubscriber(ObjectType::Codeunit, CodeUnit::SDGApprovalMgtCuExtension, 'OnSendPayrollBatchForApproval', '', false, false)]
//     procedure RunworkflowOnSendPayrollBatchForApproval(var PayBatch: Record "SDGPayroll Batch")
//     begin
//         WorkflowManagement.HandleEvent(RunworkflowOnSendPayrollBatchForApprovalCode, PayBatch);
//     end;

//     [EventSubscriber(ObjectType::Codeunit, CodeUnit::SDGApprovalMgtCuExtension, 'OnCancelPayrollBatchForApproval', '', false, false)]
//     procedure RunworkflowOnCancelPayrollBatchRequest(var PayBatch: Record "SDGPayroll Batch")
//     var
//         PayBatchRec: Record "SDGPayroll Batch";
//     begin
//         WorkflowManagement.HandleEvent(RunworkflowOnCancelPayrollBatchRequestCode, PayBatch);
//         PayBatchRec.Reset();
//         PayBatchRec.SetRange("Payroll No.", PayBatch."Payroll No.");
//         if PayBatchRec.FindFirst() then begin
//             PayBatchRec."Approval Status" := PayBatchRec."Approval Status"::Open;
//             PayBatchRec.Modify();
//         end
//     end;

//     procedure RunworkflowOnSendPayrollBatchForApprovalCode(): Code[128]
//     begin
//         exit(Uppercase('RunworkflowOnSendPayrollBatchForApproval'))
//     end;

//     procedure RunworkflowOnCancelPayrollBatchRequestCode(): Code[128]
//     begin
//         EXIT(Uppercase('RunworkflowOnCancelPayrollBatchRequest'));
//     end;

//     procedure RunworkflowOnAfterReleasePayrollBatchCode(): Code[128]
//     begin
//         Exit(Uppercase('RunworkflowOnAfterReleasePayrollBatchCode'));
//     end;

//     // Bank Reconciliation
//     [EventSubscriber(ObjectType::Codeunit, CodeUnit::SDGApprovalMgtCuExtension, 'OnSendBankReconForApproval', '', false, false)]
//     procedure RunworkflowOnSendBankReconForApproval(var BankRecon: Record "Bank Acc. Reconciliation")
//     begin
//         WorkflowManagement.HandleEvent(RunworkflowOnSendBankReconForApprovalCode, BankRecon);
//     end;

//     [EventSubscriber(ObjectType::Codeunit, CodeUnit::SDGApprovalMgtCuExtension, 'OnCancelBankReconForApproval', '', false, false)]
//     procedure RunworkflowOnCancelBankReconRequest(var BankRecon: Record "Bank Acc. Reconciliation")
//     var
//         BankReconRec: Record "Bank Acc. Reconciliation";
//     begin
//         WorkflowManagement.HandleEvent(RunworkflowOnCancelBankReconRequestCode, BankRecon);
//         BankReconRec.Reset();
//         BankReconRec.SetRange("Statement Type", BankRecon."Statement Type");
//         BankReconRec.SetRange("Statement No.", BankRecon."Statement No.");
//         BankReconRec.SetRange("Bank Account No.", BankRecon."Bank Account No.");
//         if BankReconRec.FindFirst() then begin
//             BankReconRec."SDGApproval Status" := BankReconRec."SDGApproval Status"::Open;
//             BankReconRec.Modify();
//         end
//     end;

//     procedure RunworkflowOnSendBankReconForApprovalCode(): Code[128]
//     begin
//         exit(Uppercase('RunworkflowOnSendBankReconForApproval'))
//     end;

//     procedure RunworkflowOnCancelBankReconRequestCode(): Code[128]
//     begin
//         EXIT(Uppercase('RunworkflowOnCancelBankReconRequest'));
//     end;

//     procedure RunworkflowOnAfterReleaseBankReconCode(): Code[128]
//     begin
//         Exit(Uppercase('RunworkflowOnAfterReleaseBankReconCode'));
//     end;
// }