// codeunit 50101 "SDGApprovalMgtCuExtension"

// {
//     var
//         ApproverIDInserted: Boolean;
//         WorkFlowManagement: Codeunit "Workflow Management";
//         AppMgt: Codeunit "Approvals Mgmt.";
//         NoWorkflowEnabledErr: Label 'No approval workflow for this record type is enabled.';
//         WorkflowEventHandling: Codeunit SDGWorkflowEventHandlingCUExt;

//     // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnBeforeApproveSelectedApprovalRequest', '', false, false)]
//     // local procedure OnBeforeApproveSelectedApprovalRequest(var ApprovalEntry: Record "Approval Entry"; var IsHandled: Boolean)
//     // var
//     //     AppMgt: Codeunit "Approvals Mgmt.";
//     //     ApproveOnlyOpenRequestsErr: Label 'You can only approve open approval requests.';
//     // begin
//     //     CheckOpenStatus(ApprovalEntry, "Approval Action"::Approve, ApproveOnlyOpenRequestsErr);

//     //     if ApprovalEntry."Approver ID" <> UserId then
//     //         CheckUserAsApprovalAdministrator(ApprovalEntry);

//     //     ApprovalEntry.Validate(Status, ApprovalEntry.Status::Approved);
//     //     ApprovalEntry.Modify(true);
//     //     IsHandled := true;
//     // end;

//     // local procedure CheckOpenStatus(ApprovalEntry: Record "Approval Entry"; ApprovalAction: Enum "Approval Action"; ErrorMessage: Text)
//     // var
//     //     IsHandled: Boolean;
//     // begin
//     //     if ApprovalEntry.Status <> ApprovalEntry.Status::Open then
//     //         Error(ErrorMessage);
//     // end;

//     // local procedure CheckUserAsApprovalAdministrator(ApprovalEntry: Record "Approval Entry")
//     // var
//     //     UserSetup: Record "User Setup";
//     // begin
//     //     UserSetup.Get(UserId);
//     //     UserSetup.TestField("Approval Administrator");
//     // end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
//     local procedure OnApproveApprovalRequest_CustomWorkflow(var ApprovalEntry: Record "Approval Entry")
//     var
//         PaySet: Record "SDGPayroll Settings";
//         PayBatch: Record "SDGPayroll Batch";
//         BankRecon: Record "Bank Acc. Reconciliation";
//         ApprovalsMgmt: Codeunit "Approvals Mgmt.";
//         RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
//     begin
//         case ApprovalEntry."Table ID" of
//             Database::"SDGPayroll Settings":
//                 begin
//                     if PaySet.Get(ApprovalEntry."Record ID to Approve") then begin
//                         if (not ApprovalsMgmt.HasOpenApprovalEntries(PaySet.RecordId)) and
//                            (not ApprovalsMgmt.HasOpenOrPendingApprovalEntries(PaySet.RecordId)) then begin
//                             PaySet."SDGApproval Status" := PaySet."SDGApproval Status"::Approved;
//                             PaySet.Modify(true);
//                             RecordRestrictionMgt.AllowRecordUsage(PaySet);
//                         end;
//                     end;
//                 end;
//             Database::"SDGPayroll Batch":
//                 begin
//                     if PayBatch.Get(ApprovalEntry."Record ID to Approve") then begin
//                         if (not ApprovalsMgmt.HasOpenApprovalEntries(PayBatch.RecordId)) and
//                            (not ApprovalsMgmt.HasOpenOrPendingApprovalEntries(PayBatch.RecordId)) then begin
//                             PayBatch."Approval Status" := PayBatch."Approval Status"::Approved;
//                             PayBatch.Modify(true);
//                             RecordRestrictionMgt.AllowRecordUsage(PayBatch);
//                         end;
//                     end;
//                 end;
//             Database::"Bank Acc. Reconciliation":
//                 begin
//                     if BankRecon.Get(ApprovalEntry."Record ID to Approve") then begin
//                         if (not ApprovalsMgmt.HasOpenApprovalEntries(BankRecon.RecordId)) and
//                            (not ApprovalsMgmt.HasOpenOrPendingApprovalEntries(BankRecon.RecordId)) then begin
//                             BankRecon."SDGApproval Status" := BankRecon."SDGApproval Status"::Approved;
//                             BankRecon.Modify(true);
//                             RecordRestrictionMgt.AllowRecordUsage(BankRecon);
//                         end;
//                     end;
//                 end;
//         end;
//     end;

//     // local procedure UpdateApproval(var ApprovalEntry: Record "Approval Entry")
//     // var
//     //     WorkFlowEventMgt: Codeunit "Workflow Event Handling";
//     // begin
//     //     WorkflowManagement.HandleEventOnKnownWorkflowInstance(WorkFlowEventMgt.RunWorkflowOnApproveApprovalRequestCode,
//     //       ApprovalEntry, ApprovalEntry."Workflow Step Instance ID");

//     // end;

//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
//     local procedure OnRejectApprovalRequest(VAR ApprovalEntry: Record "Approval Entry")
//     var
//         RejectionComments: Page "SDGRejection Comments";
//         Comment: Text;
//         Text001: Label 'Please input rejection comment.';
//         Text002: Label 'Please confirm rejection comment.';
//     begin
//         Commit();
//         IF RejectionComments.RUNMODAL = ACTION::OK THEN BEGIN
//             Comment := RejectionComments.GetRejectComment;
//             InsertRejectionComment(Comment, ApprovalEntry);
//         END;
//     end;

//     procedure RunWorkflowOnRejectDocumentCode(): Code[128]
//     begin
//         EXIT(UPPERCASE('RunWorkflowOnAfterRejectDocument'));
//     end;

//     local procedure InsertRejectionComment(Comment: Text; ApprovalEntry: Record "Approval Entry")
//     var
//         CommentLine: Record "Approval Comment Line";
//         LineNo: Integer;
//     begin
//         IF CommentLine.FINDLAST THEN
//             LineNo := CommentLine."Entry No." + 1
//         ELSE
//             LineNo := 1;

//         CommentLine.INIT;
//         CommentLine."Entry No." := LineNo;
//         CommentLine."Table ID" := ApprovalEntry."Table ID";
//         case ApprovalEntry."Document Type" of
//             ApprovalEntry."Document Type"::" ":
//                 CommentLine."Document Type" := CommentLine."Document Type"::" ";
//             ApprovalEntry."Document Type"::"Blanket Order":
//                 CommentLine."Document Type" := CommentLine."Document Type"::"Blanket Order";
//             ApprovalEntry."Document Type"::"Credit Memo":
//                 CommentLine."Document Type" := CommentLine."Document Type"::"Credit Memo";
//             ApprovalEntry."Document Type"::Invoice:
//                 CommentLine."Document Type" := CommentLine."Document Type"::Invoice;
//             ApprovalEntry."Document Type"::Order:
//                 CommentLine."Document Type" := CommentLine."Document Type"::Order;
//             ApprovalEntry."Document Type"::Quote:
//                 CommentLine."Document Type" := CommentLine."Document Type"::Quote;
//             ApprovalEntry."Document Type"::"Return Order":
//                 CommentLine."Document Type" := CommentLine."Document Type"::"Return Order";
//         end;
//         CommentLine."Document No." := ApprovalEntry."Document No.";
//         CommentLine."SDGDocument Type Ext" := ApprovalEntry."Document Type";
//         CommentLine."Date and Time" := CREATEDATETIME(TODAY, TIME);
//         CommentLine.Comment := Comment;
//         CommentLine."Record ID to Approve" := ApprovalEntry."Record ID to Approve";
//         CommentLine."Workflow Step Instance ID" := ApprovalEntry."Workflow Step Instance ID";
//         CommentLine."User ID" := USERID;
//         CommentLine.INSERT;

//     end;


//     // Removed MinimumApprovalsReached and all custom stage logic


//     // Removed OnAfterCreateApprReqForApprTypeWorkflowUserGroup event subscriber and related custom logic


//     // Removed OnAfterCreateApprReqForApprTypeSalespersPurchaser event subscriber and related custom logic


//     // Removed OnAfterCreateApprReqForApprTypeApprover event subscriber and related custom logic


//     // Removed MakeApprovalEntry2 procedure and all custom logic for stages and SDGWorkflow User Group Code





//     // SetLimitType procedure retained for standard workflow only. No minimum approvers logic present.


//     // Payroll Settings
//     procedure CheckPaySetApprovalsWorkflowEnabled(VAR PaySet: Record "SDGPayroll Settings"): Boolean
//     begin
//         IF NOT IsPaySetApprovalsWorkflowEnabled(PaySet) THEN
//             ERROR(NoWorkflowEnabledErr);
//         EXIT(TRUE);
//     end;

//     procedure IsPaySetApprovalsWorkflowEnabled(VAR PaySet: Record "SDGPayroll Settings"): Boolean
//     begin
//         EXIT(WorkflowManagement.CanExecuteWorkflow(PaySet, WorkflowEventHandling.RunworkflowOnSendPaySetForApprovalCode));
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnSendPaySetForApproval(VAR PaySet: Record "SDGPayroll Settings")
//     begin
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnCancelPaySetForApproval(VAR PaySet: Record "SDGPayroll Settings")
//     begin
//     end;

//     // Payroll Batch Processing
//     procedure CheckPayrollBatchApprovalsWorkflowEnabled(VAR PayBatch: Record "SDGPayroll Batch"): Boolean
//     begin
//         IF NOT IsPayrollBatchApprovalsWorkflowEnabled(PayBatch) THEN
//             ERROR(NoWorkflowEnabledErr);
//         EXIT(TRUE);
//     end;

//     procedure IsPayrollBatchApprovalsWorkflowEnabled(VAR PayBatch: Record "SDGPayroll Batch"): Boolean
//     begin
//         EXIT(WorkflowManagement.CanExecuteWorkflow(PayBatch, WorkflowEventHandling.RunworkflowOnSendPayrollBatchForApprovalCode));
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnSendPayrollBatchForApproval(VAR PayBatch: Record "SDGPayroll Batch")
//     begin
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnCancelPayrollBatchForApproval(VAR PayBatch: Record "SDGPayroll Batch")
//     begin
//     end;


//     // Bank Reconciliation
//     procedure CheckBankReconApprovalsWorkflowEnabled(VAR BankRecon: Record "Bank Acc. Reconciliation"): Boolean
//     begin
//         IF NOT IsBankReconApprovalsWorkflowEnabled(BankRecon) THEN
//             ERROR(NoWorkflowEnabledErr);
//         EXIT(TRUE);
//     end;

//     procedure IsBankReconApprovalsWorkflowEnabled(VAR BankRecon: Record "Bank Acc. Reconciliation"): Boolean
//     begin
//         EXIT(WorkflowManagement.CanExecuteWorkflow(BankRecon, WorkflowEventHandling.RunworkflowOnSendBankReconForApprovalCode));
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnSendBankReconForApproval(VAR BankRecon: Record "Bank Acc. Reconciliation")
//     begin
//     end;

//     [IntegrationEvent(false, false)]
//     procedure OnCancelBankReconForApproval(VAR BankRecon: Record "Bank Acc. Reconciliation")
//     begin
//     end;


//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnPopulateApprovalEntryArgument', '', false, false)]
//     local procedure OnPopulateApprovalEntryArgument(VAR RecRef: RecordRef; VAR ApprovalEntryArgument: Record "Approval Entry"; WorkflowStepInstance: Record "Workflow Step Instance")
//     var
//         PaySet: Record "SDGPayroll Settings";
//         PayBatch: Record "SDGPayroll Batch";
//         BankRecon: Record "Bank Acc. Reconciliation";
//     begin
//         CASE RecRef.NUMBER OF
//             Database::"SDGPayroll Settings":
//                 begin
//                     RecRef.SetTable(PaySet);
//                     ApprovalEntryArgument."Document No." := PaySet.Code;
//                     ApprovalEntryArgument."Document Type" := ApprovalEntryArgument."Document Type"::"Payroll Settings";
//                 end;
//             Database::"SDGPayroll Batch":
//                 begin
//                     RecRef.SetTable(PayBatch);
//                     ApprovalEntryArgument."Document No." := PayBatch."Payroll No.";
//                     ApprovalEntryArgument.SDGDescription := PayBatch.Description;
//                     ApprovalEntryArgument."Document Type" := ApprovalEntryArgument."Document Type"::"Payroll Batch";
//                 end;
//             Database::"Bank Acc. Reconciliation":
//                 begin
//                     RecRef.SetTable(BankRecon);
//                     ApprovalEntryArgument."Document No." := BankRecon."Statement No.";
//                     ApprovalEntryArgument."Document Type" := ApprovalEntryArgument."Document Type"::"Bank Acc. Reconciliation";
//                     ApprovalEntryArgument.SDGDescription := StrSubstNo('Bank Reconciliation - %1 - %2 - %3', BankRecon."Bank Account No.", BankRecon."Statement No.", BankRecon."Statement Type");
//                 end;
//         end;
//     end;


//     [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
//     local procedure OnSetStatusToPendingApproval(RecRef: RecordRef; VAR Variant: Variant; VAR IsHandled: Boolean)
//     var
//         PaySet: Record "SDGPayroll Settings";
//         PayBatch: Record "SDGPayroll Batch";
//         BankRecon: Record "Bank Acc. Reconciliation";
//     begin
//         Case RecRef.Number of
//             Database::"SDGPayroll Settings":
//                 begin
//                     RecRef.SetTable(PaySet);
//                     PaySet.Validate("SDGApproval Status", PaySet."SDGApproval Status"::"Pending Approval");
//                     PaySet.Modify(true);
//                     Variant := PaySet;
//                     IsHandled := true; // Allow base logic to run
//                 end;
//             Database::"SDGPayroll Batch":
//                 begin
//                     RecRef.SetTable(PayBatch);
//                     PayBatch.Validate("Approval Status", PayBatch."Approval Status"::"Pending Approval");
//                     PayBatch.Modify(true);
//                     Variant := PayBatch;
//                     IsHandled := true; // Allow base logic to run
//                 end;
//             Database::"Bank Acc. Reconciliation":
//                 begin
//                     RecRef.SetTable(BankRecon);
//                     BankRecon.Validate("SDGApproval Status", BankRecon."SDGApproval Status"::"Pending Approval");
//                     BankRecon.Modify(true);
//                     Variant := BankRecon;
//                     IsHandled := true; // Allow base logic to run
//                 end;
//         End;
//     end;

//     procedure GetDocumentApprovers(DocumentNo: code[20]; TableId: Integer; var PreparedBy: record "User Setup"; var CheckedBy: Record "User Setup"; var ApprovedBy: Record "User Setup"; var ApprovalDates: array[3] of Date)
//     var
//         UserSetUp: record "User Setup";
//         ApprovalEntry, ApprovalEntry2, ApprovalEntries, ApprovalEntry3 : record "Approval Entry";
//     begin
//         Clear(PreparedBy);
//         Clear(CheckedBy);
//         Clear(ApprovedBy);

//         ApprovalEntry.Reset();
//         ApprovalEntry.SetRange("Table ID", TableId);
//         ApprovalEntry.SetRange("Document No.", DocumentNo);
//         ApprovalEntry.SetFilter(Status, '<>%1', ApprovalEntry.Status::Canceled);
//         if ApprovalEntry.FindSet() then begin
//             //Prepared By
//             PreparedBy.Reset();
//             PreparedBy.SetRange("User ID", ApprovalEntry."Sender ID");
//             if PreparedBy.FindFirst() then;
//             ApprovalDates[1] := DT2Date(ApprovalEntry."Date-Time Sent for Approval");

//             //Approved By
//             ApprovalEntry3.Copy(ApprovalEntry);
//             IF ApprovalEntry3.FindLast() then begin
//                 if ApprovalEntry3.Status = ApprovalEntry3.Status::Approved then begin
//                     ApprovedBy.Reset();
//                     ApprovedBy.SetRange("User ID", ApprovalEntry3."Approver ID");
//                     if ApprovedBy.FindLast() then begin
//                         ApprovalDates[3] := DT2Date(ApprovalEntry."Last Date-Time Modified");
//                     end;
//                 end;
//             end;
//             //Checked By
//             ApprovalEntry2.Reset();
//             ApprovalEntry2.SetRange("Table ID", TableId);
//             ApprovalEntry2.SetRange("Document No.", DocumentNo);
//             ApprovalEntry2.SetFilter("Approver ID", '<>%1&<>%2', PreparedBy."User ID", ApprovedBy."User ID");
//             ApprovalEntry2.SetRange(Status, ApprovalEntry2.Status::Approved);
//             if ApprovalEntry2.FindLast() then begin
//                 CheckedBy.Reset();
//                 CheckedBy.SetRange("User ID", ApprovalEntry2."Approver ID");
//                 if CheckedBy.FindLast() then begin
//                     ApprovalDates[2] := DT2Date(ApprovalEntry2."Last Date-Time Modified");
//                 end
//             end else begin//Prepared By == Checker
//                 ApprovalEntry2.SetRange("Approver ID");
//                 ApprovalEntry2.SetRange("Approver ID", PreparedBy."User ID");
//                 if ApprovalEntry2.FindFirst() then begin
//                     CheckedBy.Reset();
//                     CheckedBy.SetRange("User ID", ApprovalEntry2."Approver ID");
//                     if CheckedBy.FindLast() then begin
//                         ApprovalDates[2] := DT2Date(ApprovalEntry2."Last Date-Time Modified");
//                     end;
//                 end;
//             end;
//         end;
//     end;

//     procedure GetDocumentApproversWithDateTime(DocumentNo: code[20]; TableId: Integer; var PreparedBy: record "User Setup"; var CheckedBy: Record "User Setup"; var ApprovedBy: Record "User Setup"; var ApprovalDates: array[3] of DateTime)
//     var
//         UserSetUp: record "User Setup";
//         ApprovalEntry, ApprovalEntry2, ApprovalEntries, ApprovalEntry3 : record "Approval Entry";
//     begin
//         Clear(PreparedBy);
//         Clear(CheckedBy);
//         Clear(ApprovedBy);

//         ApprovalEntry.Reset();
//         ApprovalEntry.SetRange("Table ID", TableId);
//         ApprovalEntry.SetRange("Document No.", DocumentNo);
//         ApprovalEntry.SetFilter(Status, '<>%1', ApprovalEntry.Status::Canceled);
//         if ApprovalEntry.FindSet() then begin
//             //Prepared By
//             PreparedBy.Reset();
//             PreparedBy.SetRange("User ID", ApprovalEntry."Sender ID");
//             if PreparedBy.FindFirst() then;
//             ApprovalDates[1] := (ApprovalEntry."Date-Time Sent for Approval");

//             //Approved By
//             ApprovalEntry3.Copy(ApprovalEntry);
//             IF ApprovalEntry3.FindLast() then begin
//                 if ApprovalEntry3.Status = ApprovalEntry3.Status::Approved then begin
//                     ApprovedBy.Reset();
//                     ApprovedBy.SetRange("User ID", ApprovalEntry3."Approver ID");
//                     if ApprovedBy.FindLast() then begin
//                         ApprovalDates[3] := (ApprovalEntry3."Last Date-Time Modified");
//                     end;
//                 end;
//             end;
//             //Checked By
//             ApprovalEntry2.Reset();
//             ApprovalEntry2.SetRange("Table ID", TableId);
//             ApprovalEntry2.SetRange("Document No.", DocumentNo);
//             ApprovalEntry2.SetFilter("Approver ID", '<>%1&<>%2', PreparedBy."User ID", ApprovedBy."User ID");
//             ApprovalEntry2.SetRange(Status, ApprovalEntry2.Status::Approved);
//             if ApprovalEntry2.FindLast() then begin
//                 CheckedBy.Reset();
//                 CheckedBy.SetRange("User ID", ApprovalEntry2."Approver ID");
//                 if CheckedBy.FindLast() then begin
//                     ApprovalDates[2] := (ApprovalEntry2."Last Date-Time Modified");
//                 end
//             end else begin//Prepared By == Checker
//                 ApprovalEntry2.SetRange("Approver ID");
//                 ApprovalEntry2.SetRange("Approver ID", PreparedBy."User ID");
//                 if ApprovalEntry2.FindFirst() then begin
//                     CheckedBy.Reset();
//                     CheckedBy.SetRange("User ID", ApprovalEntry2."Approver ID");
//                     if CheckedBy.FindLast() then begin
//                         ApprovalDates[2] := (ApprovalEntry2."Last Date-Time Modified");
//                     end;
//                 end;
//             end;
//         end;
//     end;

//     procedure GetSendForApprovalBy(RecordID: RecordId): Code[50]
//     var
//         ApprovalEntry: Record "Approval Entry";
//     begin
//         ApprovalEntry.Reset();
//         ApprovalEntry.SetRange("Record ID to Approve", RecordID);
//         ApprovalEntry.SetFilter(Status, '<>%1&<>%2', ApprovalEntry.Status::Rejected, ApprovalEntry.Status::Canceled);
//         if ApprovalEntry.FindFirst() then
//             exit(ApprovalEntry."Sender ID");
//     end;

// }