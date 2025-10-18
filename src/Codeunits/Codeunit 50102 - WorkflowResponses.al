// codeunit 50102 SDGWorkFlowEventResponseCUExt
// {
//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnAddWorkflowResponsePredecessorsToLibrary', '', false, false)]
//     local procedure OnAddWorkflowResponsePredecessorsToLibrary(ResponseFunctionName: Code[128])
//     var
//         WorkflowEventHandling: Codeunit SDGWorkflowEventHandlingCUExt;
//         WorkFlowResponse: Codeunit "Workflow Response Handling";
//     begin
//         CASE ResponseFunctionName OF
//             WorkFlowResponse.SetStatusToPendingApprovalCode:
//                 BEGIN
//                     // Payroll Settings
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.SetStatusToPendingApprovalCode, WorkflowEventHandling.RunworkflowOnSendPaySetForApprovalCode);
//                     // Payroll Batch
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.SetStatusToPendingApprovalCode, WorkflowEventHandling.RunworkflowOnSendPayrollBatchForApprovalCode);
//                     // Bank Reconciliation
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.SetStatusToPendingApprovalCode, WorkflowEventHandling.RunworkflowOnSendBankReconForApprovalCode);
//                 END;
//             WorkFlowResponse.CreateApprovalRequestsCode:
//                 BEGIN
//                     //Payroll Settings
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.CreateApprovalRequestsCode, WorkflowEventHandling.RunworkflowOnSendPaySetForApprovalCode);
//                     // Payroll Batch
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.CreateApprovalRequestsCode, WorkflowEventHandling.RunworkflowOnSendPayrollBatchForApprovalCode);
//                     // Bank Reconciliation
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.CreateApprovalRequestsCode, WorkflowEventHandling.RunworkflowOnSendBankReconForApprovalCode);
//                 END;
//             WorkFlowResponse.SendApprovalRequestForApprovalCode:
//                 BEGIN
//                     //Payroll Settings
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.SendApprovalRequestForApprovalCode, WorkflowEventHandling.RunworkflowOnSendPaySetForApprovalCode);
//                     // Payroll Batch
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.SendApprovalRequestForApprovalCode, WorkflowEventHandling.RunworkflowOnSendPayrollBatchForApprovalCode);
//                     // Bank Reconciliation
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.SendApprovalRequestForApprovalCode, WorkflowEventHandling.RunworkflowOnSendBankReconForApprovalCode);
//                 END;
//             WorkFlowResponse.OpenDocumentCode:
//                 BEGIN
//                     //Payroll Settings
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.OpenDocumentCode, WorkflowEventHandling.RunworkflowOnCancelPaySetRequestCode);
//                     // Payroll Batch
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.OpenDocumentCode, WorkflowEventHandling.RunworkflowOnCancelPayrollBatchRequestCode);
//                     // Bank Reconciliation
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.OpenDocumentCode, WorkflowEventHandling.RunworkflowOnCancelBankReconRequestCode);
//                 END;
//             WorkFlowResponse.CancelAllApprovalRequestsCode:
//                 BEGIN
//                     //Payroll Settings
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.CancelAllApprovalRequestsCode, WorkflowEventHandling.RunworkflowOnCancelPaySetRequestCode);
//                     // Payroll Batch
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.CancelAllApprovalRequestsCode, WorkflowEventHandling.RunworkflowOnCancelPayrollBatchRequestCode);
//                     // Bank Reconciliation
//                     WorkFlowResponse.AddResponsePredecessor(WorkFlowResponse.CancelAllApprovalRequestsCode, WorkflowEventHandling.RunworkflowOnCancelBankReconRequestCode);
//                 END;
//         END;
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', false, false)]
//     local procedure OnReleaseDocument(RecRef: RecordRef; VAR Handled: Boolean)
//     var
//         VarVariant: Variant;
//         ReleaseDoc: Codeunit "SDGDocument Release";
//         PaySet: Record "SDGPayroll Settings";
//         PayBatch: Record "SDGPayroll Batch";
//         BankRecon: Record "Bank Acc. Reconciliation";
//     begin
//         VarVariant := RecRef;
//         CASE RecRef.NUMBER OF
//             // Payroll Settings
//             Database::"SDGPayroll Settings":
//                 begin
//                     PaySet.SetView(RecRef.GetView());
//                     Handled := true;
//                     ReleaseDoc.PayrollSetRelease(VarVariant);
//                 end;
//             // Payroll Batch
//             Database::"SDGPayroll Batch":
//                 begin
//                     PayBatch.SetView(RecRef.GetView());
//                     Handled := true;
//                     ReleaseDoc.PayrollBatchRelease(VarVariant);
//                 end;
//             // Bank Reconciliation
//             Database::"Bank Acc. Reconciliation":
//                 begin
//                     BankRecon.SetView(RecRef.GetView());
//                     Handled := true;
//                     ReleaseDoc.BankReconRelease(VarVariant);
//                 end;
//         end;
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', false, false)]
//     local procedure OnOpenDocument(RecRef: RecordRef; VAR Handled: Boolean)
//     var
//         VarVariant: Variant;
//         ReleaseDoc: Codeunit "SDGDocument Release";
//         PaySet: Record "SDGPayroll Settings";
//         PayBatch: Record "SDGPayroll Batch";
//         BankRecon: Record "Bank Acc. Reconciliation";
//     begin
//         VarVariant := RecRef;
//         CASE RecRef.NUMBER OF
//             // Payroll Settings
//             Database::"SDGPayroll Settings":
//                 begin
//                     PaySet.SetView(RecRef.GetView());
//                     Handled := true;
//                     ReleaseDoc.PayrollSetReopen(VarVariant);
//                 end;
//             // Payroll Batch
//             Database::"SDGPayroll Batch":
//                 begin
//                     PayBatch.SetView(RecRef.GetView());
//                     Handled := true;
//                     ReleaseDoc.PayrollBatchReopen(VarVariant);
//                 end;
//             // Bank Reconciliation
//             Database::"Bank Acc. Reconciliation":
//                 begin
//                     BankRecon.SetView(RecRef.GetView());
//                     Handled := true;
//                     ReleaseDoc.BankReconReopen(VarVariant);
//                 end;
//         end;

//     end;

//     local procedure PostDocumentPurchase(PurchaseHeaderRec: Record "Purchase Header"; PostingCodeunitID: Integer; Navigate: Enum "Navigate After Posting")
//     var
//         PurchaseHeader: Record "Purchase Header";
//         PurchInvHeader: Record "Purch. Inv. Header";
//         LinesInstructionMgt: Codeunit "Lines Instruction Mgt.";
//         InstructionMgt: Codeunit "Instruction Mgt.";
//         IsScheduledPosting: Boolean;
//         ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
//         OfficeMgt: Codeunit "Office Management";
//         ErrorContextElement: Codeunit "Error Context Element";
//         ErrorMessageMgt: Codeunit "Error Message Management";
//         ErrorMessageHandler: Codeunit "Error Message Handler";
//         IsSuccess: Boolean;
//         DocumentIsPosted: Boolean;
//         IsOfficeAddin: Boolean;
//     begin
//         if ApplicationAreaMgmtFacade.IsFoundationEnabled then
//             LinesInstructionMgt.PurchaseCheckAllLinesHaveQuantityAssigned(PurchaseHeaderRec);

//         if not PurchaseHeaderRec.IsApprovedForPosting() then
//             exit;

//         Commit();
//         ErrorMessageMgt.Activate(ErrorMessageHandler);
//         ErrorMessageMgt.PushContext(ErrorContextElement, PurchaseHeaderRec.RecordId, 0, '');
//         IsSuccess := CODEUNIT.Run(PostingCodeunitID, PurchaseHeaderRec);
//         if not IsSuccess then
//             ErrorMessageHandler.ShowErrors();

//         IsScheduledPosting := PurchaseHeaderRec."Job Queue Status" = PurchaseHeaderRec."Job Queue Status"::"Scheduled for Posting";
//         DocumentIsPosted := (not PurchaseHeader.Get(PurchaseHeaderRec."Document Type", PurchaseHeaderRec."No.")) or IsScheduledPosting;

//         IsOfficeAddin := OfficeMgt.IsAvailable;
//         case Navigate of
//             "Navigate After Posting"::"Posted Document":
//                 begin
//                     if IsOfficeAddin then begin
//                         PurchInvHeader.SetRange("Pre-Assigned No.", PurchaseHeaderRec."No.");
//                         PurchInvHeader.SetRange("Order No.", '');
//                         if PurchInvHeader.FindFirst then
//                             PAGE.Run(PAGE::"Posted Purchase Invoice", PurchInvHeader);
//                     end else
//                         if InstructionMgt.IsEnabled(InstructionMgt.ShowPostedConfirmationMessageCode) then
//                             ShowPostedConfirmationMessagePurchase(PurchaseHeaderRec."No.");
//                 end;
//             "Navigate After Posting"::"New Document":
//                 if DocumentIsPosted then begin
//                     Clear(PurchaseHeader);
//                     PurchaseHeader.Init();
//                     PurchaseHeader.Validate("Document Type", PurchaseHeader."Document Type"::Invoice);
//                     PurchaseHeader.Insert(true);
//                     PAGE.Run(PAGE::"Purchase Invoice", PurchaseHeader);
//                 end;
//         end;


//     end;

//     local procedure ShowPostedConfirmationMessagePurchase(PreAssignedNo: Code[20])
//     var
//         PurchInvHeader: Record "Purch. Inv. Header";
//         InstructionMgt: Codeunit "Instruction Mgt.";
//         OpenPostedPurchaseInvQst: Label 'The invoice is posted as number %1 and moved to the Posted Purchase Invoices window.\\Do you want to open the posted invoice?', Comment = '%1 = posted document number';
//     begin
//         PurchInvHeader.SetRange("Pre-Assigned No.", PreAssignedNo);
//         PurchInvHeader.SetRange("Order No.", '');
//         if PurchInvHeader.FindFirst then
//             if InstructionMgt.ShowConfirm(StrSubstNo(OpenPostedPurchaseInvQst, PurchInvHeader."No."),
//                  InstructionMgt.ShowPostedConfirmationMessageCode)
//             then
//                 PAGE.Run(PAGE::"Posted Purchase Invoice", PurchInvHeader);
//     end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
//     local procedure OnAfterReleaseSalesDoc(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean; var LinesWereModified: Boolean)
//     var
//         myInt: Integer;
//     begin
//         PostDocumentSales(SalesHeader, CODEUNIT::"Sales-Post (Yes/No)", "Navigate After Posting"::"Posted Document");
//     end;

//     local procedure PostDocumentSales(SalesHeaderRec: Record "Sales Header"; PostingCodeunitID: Integer; Navigate: Enum "Navigate After Posting")
//     var
//         SalesHeader: Record "Sales Header";
//         SalesInvoiceHeader: Record "Sales Invoice Header";
//         OfficeMgt: Codeunit "Office Management";
//         InstructionMgt: Codeunit "Instruction Mgt.";
//         PreAssignedNo: Code[20];
//         IsScheduledPosting: Boolean;
//         ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
//         LinesInstructionMgt: Codeunit "Lines Instruction Mgt.";
//         ErrorContextElement: Codeunit "Error Context Element";
//         ErrorMessageMgt: Codeunit "Error Message Management";
//         ErrorMessageHandler: Codeunit "Error Message Handler";
//         IsSuccess: Boolean;
//         DocumentIsPosted: Boolean;
//     begin
//         if ApplicationAreaMgmtFacade.IsFoundationEnabled then
//             LinesInstructionMgt.SalesCheckAllLinesHaveQuantityAssigned(SalesHeaderRec);
//         PreAssignedNo := SalesHeaderRec."No.";

//         if not SalesHeaderRec.IsApprovedForPosting then
//             exit;

//         Commit();
//         ErrorMessageMgt.Activate(ErrorMessageHandler);
//         ErrorMessageMgt.PushContext(ErrorContextElement, SalesHeaderRec.RecordId, 0, '');
//         IsSuccess := CODEUNIT.Run(PostingCodeunitID, SalesHeaderRec);
//         if not IsSuccess then
//             ErrorMessageHandler.ShowErrors;

//         IsScheduledPosting := SalesHeaderRec."Job Queue Status" = SalesHeaderRec."Job Queue Status"::"Scheduled for Posting";
//         DocumentIsPosted := (not SalesHeader.Get(SalesHeaderRec."Document Type", SalesHeaderRec."No.")) or IsScheduledPosting;

//         if PostingCodeunitID <> CODEUNIT::"Sales-Post (Yes/No)" then
//             exit;

//         if OfficeMgt.IsAvailable then begin
//             SalesInvoiceHeader.SetCurrentKey("Pre-Assigned No.");
//             SalesInvoiceHeader.SetRange("Pre-Assigned No.", PreAssignedNo);
//             if SalesInvoiceHeader.FindFirst then
//                 PAGE.Run(PAGE::"Posted Sales Invoice", SalesInvoiceHeader);
//         end else
//             case Navigate of
//                 "Navigate After Posting"::"Posted Document":
//                     if InstructionMgt.IsEnabled(InstructionMgt.ShowPostedConfirmationMessageCode) then
//                         ShowPostedConfirmationMessageSales(PreAssignedNo);
//                 "Navigate After Posting"::"New Document":
//                     if DocumentIsPosted then begin
//                         SalesHeader.Init();
//                         SalesHeader.Validate("Document Type", SalesHeader."Document Type"::Invoice);
//                         SalesHeader.Insert(true);
//                         PAGE.Run(PAGE::"Sales Invoice", SalesHeader);
//                     end;
//             end;
//     end;

//     local procedure ShowPostedConfirmationMessageSales(PreAssignedNo: Code[20])
//     var
//         SalesInvoiceHeader: Record "Sales Invoice Header";
//         InstructionMgt: Codeunit "Instruction Mgt.";
//         OpenPostedSalesInvQst: Label 'The invoice is posted as number %1 and moved to the Posted Sales Invoices window.\\Do you want to open the posted invoice?', Comment = '%1 = posted document number';
//     begin
//         SalesInvoiceHeader.SetCurrentKey("Pre-Assigned No.");
//         SalesInvoiceHeader.SetRange("Pre-Assigned No.", PreAssignedNo);
//         if SalesInvoiceHeader.FindFirst then
//             if InstructionMgt.ShowConfirm(StrSubstNo(OpenPostedSalesInvQst, SalesInvoiceHeader."No."),
//                  InstructionMgt.ShowPostedConfirmationMessageCode)
//             then
//                 PAGE.Run(PAGE::"Posted Sales Invoice", SalesInvoiceHeader);
//     end;
// }