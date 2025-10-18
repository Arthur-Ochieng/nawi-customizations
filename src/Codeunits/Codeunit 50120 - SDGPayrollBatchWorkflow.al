codeunit 50120 "SDG Payroll Batch Workflow"
{
    Permissions = TableData "Approval Entry" = rimd,
                  TableData "Document Attachment" = rimd;

    trigger OnRun()
    begin
    end;

    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        PendingApprovalMsg: Label 'An approval request has been sent.';
        PendingBatchApprovalExistsErr: Label 'An approval request already exists for this payroll batch.';
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
        WorkflowManagement: Codeunit "Workflow Management";
        NoWorkflowEnabledErr: Label 'No approval workflow for this record type is enabled.';
        ApprovalReqCanceledMsg: Label 'The approval request for the selected record has been canceled.';
        PayrollBatchSendForApprovalEventDescTxt: Label 'Approval of a Payroll Batch is requested.';
        PayrollBatchApprovalRequestCancelEventDescTxt: Label 'An approval request for a Payroll Batch is canceled.';
        RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
        RestrictBatchUsageDetailsTxt: Label 'The restriction was imposed because the Payroll Batch requires approval.';
        MandatoryAttachmentCommentMsg: Label 'Attachments and Approval Comments are required before sending Document for Approval';
        SDGPayrollBatchApprWorkflowCodeTxt: Label 'SDGPAYBATCH', Locked = true;
        SDGPayrollBatchApprWorkflowDescTxt: Label 'SDG Payroll Batch Approval Workflow';
        SDGPayrollBatchCategoryTxt: Label 'SDGPAYROLLBATCH', Locked = true;
        WorkflowUserGroupHandler: Codeunit "SDGWorkflowUserGroupHandler";

    // Payroll Batch Workflow Functions

    procedure ApprovePayrollBatchRequest(PayrollBatch: Record "SDGPayroll Batch")
    var
        ApprovalEntry: Record "Approval Entry";
        NextApprovalEntries: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, PayrollBatch.RecordId) then begin
            // First, update the current approval entry status
            ApprovalEntry.Validate(Status, ApprovalEntry.Status::Approved);
            //ApprovalEntry.Modify(true);

            // Now check if there are any other open approval entries for this document
            if not ApprovalsMgmt.HasOpenApprovalEntries(PayrollBatch.RecordId) then begin
                // No more open entries, check if there are any created entries with a higher sequence number
                NextApprovalEntries.Reset();
                NextApprovalEntries.SetRange("Table ID", Database::"SDGPayroll Batch");
                NextApprovalEntries.SetRange("Document No.", PayrollBatch."Payroll No.");
                NextApprovalEntries.SetRange(Status, NextApprovalEntries.Status::Created);
                if NextApprovalEntries.FindSet() then begin
                    // Activate the next sequence entries
                    repeat
                        NextApprovalEntries.Status := NextApprovalEntries.Status::Open;
                    //NextApprovalEntries.Modify();
                    until NextApprovalEntries.Next() = 0;
                end else begin
                    // No more sequences to activate, update the document status
                    PayrollBatch."Approval Status" := PayrollBatch."Approval Status"::Approved;
                    PayrollBatch.Modify(true);
                end;
            end;
        end;
    end;

    procedure CheckPayrollBatchApprovalsWorkflowEnabled(var PayrollBatch: Record "SDGPayroll Batch"): Boolean
    begin
        //if not WorkflowManagement.CanExecuteWorkflow(PayrollBatch, RunWorkflowOnSendPayrollBatchForApprovalCode) then
        //Error(NoWorkflowEnabledErr);
        exit(true);
    end;

    procedure DelegatePayrollBatchRequest(PayrollBatch: Record "SDGPayroll Batch")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, PayrollBatch.RecordId) then
            ApprovalsMgmt.DelegateRecordApprovalRequest(PayrollBatch.RecordId);
    end;

    procedure IsPayrollBatchApprovalsWorkflowEnabled(var PayrollBatch: Record "SDGPayroll Batch"): Boolean
    begin
        exit(WorkflowManagement.CanExecuteWorkflow(PayrollBatch, RunWorkflowOnSendPayrollBatchForApprovalCode));
    end;

    procedure RejectPayrollBatchRequest(PayrollBatch: Record "SDGPayroll Batch")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, PayrollBatch.RecordId) then
            ApprovalsMgmt.RejectRecordApprovalRequest(PayrollBatch.RecordId);
    end;

    procedure ShowPayrollBatchApprovalEntries(var PayrollBatch: Record "SDGPayroll Batch")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetFilter("Table ID", '%1', Database::"SDGPayroll Batch");
        ApprovalEntry.SetFilter("Record ID to Approve", '%1', PayrollBatch.RecordId);
        ApprovalEntry.SetRange("Related to Change", false);
        Page.Run(Page::"Approval Entries", ApprovalEntry);
    end;

    procedure TryCancelPayrollBatchApprovalRequest(var PayrollBatch: Record "SDGPayroll Batch")
    var
        WorkflowWebhookManagement: Codeunit "Workflow Webhook Management";
    begin
        if ApprovalsMgmt.CanCancelApprovalForRecord(PayrollBatch.RecordId) = false then
            Error('Approval request for payroll batch %1 can only be cancelled by the sender or approval administrator', PayrollBatch."Payroll No.");
        OnCancelPayrollBatchApprovalRequest(PayrollBatch);
        RunWorkflowOnCancelPayrollBatchApprovalRequest(PayrollBatch);
        WorkflowWebhookManagement.FindAndCancel(PayrollBatch.RecordId);
        // Message(ApprovalReqCanceledMsg);
    end;

    procedure TrySendPayrollBatchApprovalRequest(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        CheckPayrollBatchApprovalsWorkflowEnabled(PayrollBatch);
        if ApprovalsMgmt.HasOpenApprovalEntries(PayrollBatch.RecordId) then
            Error(PendingBatchApprovalExistsErr);
        ValidatePayrollBatchForApproval(PayrollBatch);
        OnSendPayrollBatchForApproval(PayrollBatch);
        RunWorkflowOnSendPayrollBatchForApproval(PayrollBatch);
        // Message(PendingApprovalMsg);
    end;

    local procedure ValidatePayrollBatchForApproval(var PayrollBatch: Record "SDGPayroll Batch")
    var
        DocumentAttachment: Record "Document Attachment";
        ApprovalCommentLine: Record "Approval Comment Line";
        MandatoryItemMissing: Boolean;
    begin
        MandatoryItemMissing := false;
        DocumentAttachment.SetRange("Table ID", Database::"SDGPayroll Batch");
        DocumentAttachment.SetRange("No.", PayrollBatch."Payroll No.");
        if not DocumentAttachment.FindFirst() then
            MandatoryItemMissing := true;
        ApprovalCommentLine.SetRange("Table ID", Database::"SDGPayroll Batch");
        ApprovalCommentLine.SetRange("Record ID to Approve", PayrollBatch.RecordId);
        if not ApprovalCommentLine.FindFirst() then
            MandatoryItemMissing := true;
        if MandatoryItemMissing then
            Error(MandatoryAttachmentCommentMsg);
    end;

    // Helper functions for attachments and comments

    procedure AddPayrollBatchApprovalComments(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        ApprovalsMgmt.GetApprovalComment(PayrollBatch);
    end;

    procedure AddPayrollBatchAttachments(var PayrollBatch: Record "SDGPayroll Batch")
    var
        DocumentAttachmentDetails: Page "Document Attachment Details";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(PayrollBatch);
        DocumentAttachmentDetails.OpenForRecRef(RecRef);
        DocumentAttachmentDetails.RunModal();
    end;

    // Workflow code functions

    procedure RunWorkflowOnCancelPayrollBatchApprovalRequestCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnCancelPayrollBatchApprovalRequest'));
    end;

    procedure RunWorkflowOnSendPayrollBatchForApprovalCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnSendPayrollBatchForApproval'));
    end;

    // Restriction management

    local procedure RestrictPayrollBatch(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        if PayrollBatch.IsTemporary() then
            exit;
        if PayrollBatch."Approval Status" <> PayrollBatch."Approval Status"::Open then
            exit;
        if IsPayrollBatchApprovalsWorkflowEnabled(PayrollBatch) then
            RecordRestrictionMgt.RestrictRecordUsage(PayrollBatch, RestrictBatchUsageDetailsTxt);
    end;

    // Workflow handlers

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', true, true)]
    procedure AddEventToLibrary()
    begin
        WorkflowEventHandling.AddEventToLibrary(RunWorkflowOnSendPayrollBatchForApprovalCode,
            Database::"SDGPayroll Batch", PayrollBatchSendForApprovalEventDescTxt, 0, false);
        WorkflowEventHandling.AddEventToLibrary(RunWorkflowOnCancelPayrollBatchApprovalRequestCode,
            Database::"SDGPayroll Batch", PayrollBatchApprovalRequestCancelEventDescTxt, 0, false);
    end;

    // Integration events

    [IntegrationEvent(false, false)]
    procedure OnCancelPayrollBatchApprovalRequest(var PayrollBatch: Record "SDGPayroll Batch")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnSendPayrollBatchForApproval(var PayrollBatch: Record "SDGPayroll Batch")
    begin
    end;

    procedure RunWorkflowOnCancelPayrollBatchApprovalRequest(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnCancelPayrollBatchApprovalRequestCode, PayrollBatch);
    end;

    procedure RunWorkflowOnSendPayrollBatchForApproval(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnSendPayrollBatchForApprovalCode, PayrollBatch);
    end;

    // Workflow template initialization

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAfterInitWorkflowTemplates', '', false, false)]
    local procedure InsertSDGPayrollBatchApprovalWorkflowTemplates()
    begin
        InsertSDGPayrollBatchApprovalWorkflowTemplate();
    end;

    local procedure InsertSDGPayrollBatchApprovalWorkflowTemplate()
    var
        Workflow: Record Workflow;
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        Workflow.Reset();
        Workflow.SetRange(Code, 'MS-' + SDGPayrollBatchApprWorkflowCodeTxt);
        Workflow.SetRange(Template, true);
        if not Workflow.IsEmpty() then
            exit;
        Workflow.Reset();
        WorkflowSetup.InsertWorkflowTemplate(Workflow, SDGPayrollBatchApprWorkflowCodeTxt, SDGPayrollBatchApprWorkflowDescTxt, SDGPayrollBatchCategoryTxt);
        InsertSDGPayrollBatchApprovalWorkflowDetails(Workflow);
        WorkflowSetup.MarkWorkflowAsTemplate(Workflow);
    end;

    local procedure InsertSDGPayrollBatchApprovalWorkflowDetails(var Workflow: Record Workflow)
    var
        WorkflowStepArgument: Record "Workflow Step Argument";
        WorkflowSetup: Codeunit "Workflow Setup";
        WorkflowResponseHandling: Codeunit "Workflow Response Handling";
        BlankDateFormula: DateFormula;
        PayrollBatch: Record "SDGPayroll Batch";
        Responses: Text;
    begin
        WorkflowSetup.InitWorkflowStepArgument(WorkflowStepArgument,
            WorkflowStepArgument."Approver Type"::"Salesperson/Purchaser",
            WorkflowStepArgument."Approver Limit Type"::"Direct Approver",
            0, '', BlankDateFormula, true);
        Responses := StrSubstNo('%1|%2|%3|%4',
            WorkflowResponseHandling.SetStatusToPendingApprovalCode(),
            WorkflowResponseHandling.SendApprovalRequestForApprovalCode(),
            WorkflowResponseHandling.CancelAllApprovalRequestsCode(),
            WorkflowResponseHandling.OpenDocumentCode());
        WorkflowSetup.InsertDocApprovalWorkflowSteps(Workflow,
            BuildPayrollBatchApprovalWorkflowEventConditions(PayrollBatch."Approval Status"::Open),
            RunWorkflowOnSendPayrollBatchForApprovalCode(),
            Responses,
            RunWorkflowOnCancelPayrollBatchApprovalRequestCode(),
            WorkflowStepArgument, true);
    end;

    local procedure BuildPayrollBatchApprovalWorkflowEventConditions(Status: Enum "SDGPB Approval Status"): Text
    var
        BatchCondnTxt: Label '<?xml version="1.0" encoding="utf-8" standalone="yes"?><ReportParameters><DataItems><DataItem name="Payroll Batch">%1</DataItem></DataItems></ReportParameters>', Locked = true;
        WorkflowSetup: Codeunit "Workflow Setup";
        PayrollBatch: Record "SDGPayroll Batch";
    begin
        PayrollBatch.SetRange("Approval Status", Status);
        exit(StrSubstNo(BatchCondnTxt, WorkflowSetup.Encode(PayrollBatch.GetView(false))));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAddWorkflowCategoriesToLibrary', '', false, false)]
    local procedure AddWorkflowCategories()
    var
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        WorkflowSetup.InsertWorkflowCategory(SDGPayrollBatchCategoryTxt, SDGPayrollBatchApprWorkflowDescTxt);
    end;

    // Event subscribers for handling the workflow events
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SDG Payroll Batch Workflow", 'OnSendPayrollBatchForApproval', '', false, false)]
    local procedure RunWorkflowOnSendPayrollBatchForApprovalEvent(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnSendPayrollBatchForApprovalCode(), PayrollBatch);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SDG Payroll Batch Workflow", 'OnCancelPayrollBatchApprovalRequest', '', false, false)]
    local procedure RunWorkflowOnCancelPayrollBatchApprovalRequestEvent(var PayrollBatch: Record "SDGPayroll Batch")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnCancelPayrollBatchApprovalRequestCode(), PayrollBatch);
    end;

    // Event Subscriber to set status to pending approval
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
    local procedure OnSetStatusToPendingApproval(RecRef: RecordRef; var IsHandled: Boolean; var Variant: Variant)
    var
        PayrollBatch: Record "SDGPayroll Batch";
    begin
        case RecRef.Number of
            Database::"SDGPayroll Batch":
                begin
                    RecRef.SetTable(PayrollBatch);
                    PayrollBatch."Approval Status" := PayrollBatch."Approval Status"::"Pending Approval";
                    PayrollBatch.Modify(true);
                    Variant := PayrollBatch;
                    IsHandled := true;
                end;
        end;
    end;

    // Event Subscriber to release documents
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', false, false)]
    local procedure OnReleaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        PayrollBatch: Record "SDGPayroll Batch";
    begin
        case RecRef.Number of
            Database::"SDGPayroll Batch":
                begin
                    RecRef.SetTable(PayrollBatch);
                    PayrollBatch."Approval Status" := PayrollBatch."Approval Status"::Approved;
                    PayrollBatch.Modify(true);
                    Handled := true;
                end;
        end;
    end;

    // Event Subscriber to open documents
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', false, false)]
    local procedure OnOpenDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        PayrollBatch: Record "SDGPayroll Batch";
    begin
        case RecRef.Number of
            Database::"SDGPayroll Batch":
                begin
                    RecRef.SetTable(PayrollBatch);
                    PayrollBatch."Approval Status" := PayrollBatch."Approval Status"::Open;
                    PayrollBatch.Modify(true);
                    Handled := true;
                end;
        end;
    end;

    // Event Subscriber for handling approval sequence transitions
    [EventSubscriber(ObjectType::Table, Database::"Approval Entry", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterApprovalEntryModify(var Rec: Record "Approval Entry"; var xRec: Record "Approval Entry"; RunTrigger: Boolean)
    var
        ApprovalEntry: Record "Approval Entry";
        NextApprovalEntries: Record "Approval Entry";
        PayrollBatch: Record "SDGPayroll Batch";
        RecRef: RecordRef;
    begin
        // Only proceed if this is a status change to Approved
        if (Rec.Status <> Rec.Status::Approved) or (Rec.Status = xRec.Status) then
            exit;

        ApprovalEntry := Rec;

        // We only care about Payroll Batch approvals
        if ApprovalEntry."Table ID" <> Database::"SDGPayroll Batch" then
            exit;

        // Check if this is the last approval in the current sequence
        // by looking for any remaining Open entries
        NextApprovalEntries.Reset();
        NextApprovalEntries.SetRange("Table ID", ApprovalEntry."Table ID");
        NextApprovalEntries.SetRange("Document No.", ApprovalEntry."Document No.");
        NextApprovalEntries.SetRange(Status, NextApprovalEntries.Status::Open);
        if not NextApprovalEntries.IsEmpty() then
            exit; // Still waiting for more approvals in the current sequence

        // No more open entries in current sequence, activate next sequence
        NextApprovalEntries.Reset();
        NextApprovalEntries.SetRange("Table ID", ApprovalEntry."Table ID");
        NextApprovalEntries.SetRange("Document No.", ApprovalEntry."Document No.");
        NextApprovalEntries.SetRange(Status, NextApprovalEntries.Status::Created);
        if NextApprovalEntries.FindSet() then begin
            // Activate the next sequence entries by setting their status to Open
            repeat
                NextApprovalEntries.Status := NextApprovalEntries.Status::Open;
            //NextApprovalEntries.Modify();
            until NextApprovalEntries.Next() = 0;
        end else begin
            // No more sequences to activate, update the document status
            RecRef.Get(ApprovalEntry."Record ID to Approve");
            if RecRef.Number = Database::"SDGPayroll Batch" then begin
                RecRef.SetTable(PayrollBatch);

                // Only update if there are no remaining open approvals
                if not ApprovalsMgmt.HasOpenApprovalEntries(PayrollBatch.RecordId) then begin
                    PayrollBatch."Approval Status" := PayrollBatch."Approval Status"::Approved;
                    PayrollBatch.Modify(true);
                end;
            end;
        end;
    end;

    // Event Subscriber to populate approval entry arguments
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnPopulateApprovalEntryArgument', '', false, false)]
    local procedure OnPopulateApprovalEntryArgument(var ApprovalEntryArgument: Record "Approval Entry"; var RecRef: RecordRef; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        PayrollBatch: Record "SDGPayroll Batch";
        ReqtoApp: Page "Requests to Approve";
        CurrencyFactor: Decimal;
    begin
        case RecRef.Number of
            Database::"SDGPayroll Batch":
                begin
                    RecRef.SetTable(PayrollBatch);
                    ApprovalEntryArgument."Document No." := PayrollBatch."Payroll No.";
                    ApprovalEntryArgument."Table ID" := Database::"SDGPayroll Batch";
                    PayrollBatch.CalcFields("Net Pay");
                    ApprovalEntryArgument.Amount := PayrollBatch."Net Pay";
                    CurrencyFactor := GetExchangeRate();
                    ApprovalEntryArgument."Amount (LCY)" := PayrollBatch."Net Pay" * CurrencyFactor;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Approval Entry", 'OnBeforeRecordDetails', '', false, false)]
    local procedure OnBeforeRecordDetails(var ApprovalEntry: Record "Approval Entry"; var Details: Text; var IsHandled: Boolean)
    var
        RecRef: RecordRef;
        PayBatch: Record "SDGPayroll Batch";
    begin
        case ApprovalEntry."Table ID" of
            Database::"SDGPayroll Batch":
                begin
                    if RecRef.Get(ApprovalEntry."Record ID to Approve") then begin
                        RecRef.SetTable(PayBatch);
                        Details := PayBatch.Description;
                        IsHandled := true;
                    end;
                end;
        end;
    end;

    local procedure GetExchangeRate(): Decimal
    var
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        SDate: Date;
        CurrencyCode: Code[10];
    begin
        CurrencyCode := 'KES';
        SDate := GetExchangeDate();
        if CurrencyExchangeRate.Get(CurrencyCode, SDate) then begin
            exit(CurrencyExchangeRate."Relational Exch. Rate Amount" / CurrencyExchangeRate."Exchange Rate Amount");
        end;
    end;

    local procedure GetExchangeDate(): Date
    var
        CurrencyRec: Record "Currency Exchange Rate";
    begin
        CurrencyRec.Reset();
        CurrencyRec.SetRange("Currency Code", 'KES');
        if CurrencyRec.FindLast() then
            exit(CurrencyRec."Starting Date");
    end;
}
