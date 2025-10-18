codeunit 50122 "SDG BankAccRecon Workflow"
{
    Permissions = TableData "Approval Entry" = rimd,
                  TableData "Document Attachment" = rimd;

    trigger OnRun()
    begin
    end;

    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        PendingApprovalMsg: Label 'An approval request has been sent.';
        PendingBankAccReconApprovalExistsErr: Label 'An approval request already exists for this bank account reconciliation.';
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
        WorkflowManagement: Codeunit "Workflow Management";
        NoWorkflowEnabledErr: Label 'No approval workflow for this record type is enabled.';
        ApprovalReqCanceledMsg: Label 'The approval request for the selected record has been canceled.';
        BankAccReconSendForApprovalEventDescTxt: Label 'Approval of Bank Account Reconciliation is requested.';
        BankAccReconApprovalRequestCancelEventDescTxt: Label 'An approval request for Bank Account Reconciliation is canceled.';
        RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
        RestrictBankAccReconUsageDetailsTxt: Label 'The restriction was imposed because the Bank Account Reconciliation requires approval.';
        MandatoryAttachmentCommentMsg: Label 'Attachments and Approval Comments are required before sending Document for Approval';
        SDGBankAccReconApprWorkflowCodeTxt: Label 'SDGBANKACCRECON', Locked = true;
        SDGBankAccReconApprWorkflowDescTxt: Label 'SDG Bank Account Reconciliation Approval Workflow';
        SDGBankAccReconCategoryTxt: Label 'SDGBANKACCRECON', Locked = true;

    // Bank Acc Reconciliation Workflow Functions

    procedure ApproveBankAccReconRequest(BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, BankAccRecon.RecordId) then
            ApprovalsMgmt.ApproveRecordApprovalRequest(BankAccRecon.RecordId);
    end;

    procedure CheckBankAccReconApprovalsWorkflowEnabled(var BankAccRecon: Record "Bank Acc. Reconciliation"): Boolean
    begin
        if not WorkflowManagement.CanExecuteWorkflow(BankAccRecon, RunWorkflowOnSendBankAccReconForApprovalCode) then
            Error(NoWorkflowEnabledErr);
        exit(true);
    end;

    procedure DelegateBankAccReconRequest(BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, BankAccRecon.RecordId) then
            ApprovalsMgmt.DelegateRecordApprovalRequest(BankAccRecon.RecordId);
    end;

    procedure IsBankAccReconApprovalsWorkflowEnabled(var BankAccRecon: Record "Bank Acc. Reconciliation"): Boolean
    begin
        exit(WorkflowManagement.CanExecuteWorkflow(BankAccRecon, RunWorkflowOnSendBankAccReconForApprovalCode));
    end;

    procedure RejectBankAccReconRequest(BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, BankAccRecon.RecordId) then
            ApprovalsMgmt.RejectRecordApprovalRequest(BankAccRecon.RecordId);
    end;

    procedure ShowBankAccReconApprovalEntries(var BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetFilter("Table ID", '%1', Database::"Bank Acc. Reconciliation");
        ApprovalEntry.SetFilter("Record ID to Approve", '%1', BankAccRecon.RecordId);
        ApprovalEntry.SetRange("Related to Change", false);
        Page.Run(Page::"Approval Entries", ApprovalEntry);
    end;

    procedure TryCancelBankAccReconApprovalRequest(var BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        WorkflowWebhookManagement: Codeunit "Workflow Webhook Management";
    begin
        if ApprovalsMgmt.CanCancelApprovalForRecord(BankAccRecon.RecordId) = false then
            Error('Approval request for bank account reconciliation %1 can only be cancelled by the sender or approval administrator', BankAccRecon."Statement No.");
        OnCancelBankAccReconApprovalRequest(BankAccRecon);
        RunWorkflowOnCancelBankAccReconApprovalRequest(BankAccRecon);
        WorkflowWebhookManagement.FindAndCancel(BankAccRecon.RecordId);
        // Message(ApprovalReqCanceledMsg);
    end;

    procedure TrySendBankAccReconApprovalRequest(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
        CheckBankAccReconApprovalsWorkflowEnabled(BankAccRecon);
        if ApprovalsMgmt.HasOpenApprovalEntries(BankAccRecon.RecordId) then
            Error(PendingBankAccReconApprovalExistsErr);
        ValidateBankAccReconForApproval(BankAccRecon);
        OnSendBankAccReconForApproval(BankAccRecon);
        RunWorkflowOnSendBankAccReconForApproval(BankAccRecon);
        // Message(PendingApprovalMsg);
    end;

    local procedure ValidateBankAccReconForApproval(var BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        DocumentAttachment: Record "Document Attachment";
        ApprovalCommentLine: Record "Approval Comment Line";
        MandatoryItemMissing: Boolean;
    begin
        MandatoryItemMissing := false;
        DocumentAttachment.SetRange("Table ID", Database::"Bank Acc. Reconciliation");
        DocumentAttachment.SetRange("No.", BankAccRecon."Statement No.");
        if not DocumentAttachment.FindFirst() then
            MandatoryItemMissing := true;
        ApprovalCommentLine.SetRange("Table ID", Database::"Bank Acc. Reconciliation");
        ApprovalCommentLine.SetRange("Record ID to Approve", BankAccRecon.RecordId);
        if not ApprovalCommentLine.FindFirst() then
            MandatoryItemMissing := true;
        if MandatoryItemMissing then
            Error(MandatoryAttachmentCommentMsg);
    end;

    // Helper functions for attachments and comments

    procedure AddBankAccReconApprovalComments(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
        ApprovalsMgmt.GetApprovalComment(BankAccRecon);
    end;

    procedure AddBankAccReconAttachments(var BankAccRecon: Record "Bank Acc. Reconciliation")
    var
        DocumentAttachmentDetails: Page "Document Attachment Details";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(BankAccRecon);
        DocumentAttachmentDetails.OpenForRecRef(RecRef);
        DocumentAttachmentDetails.RunModal();
    end;

    // Workflow code functions

    procedure RunWorkflowOnCancelBankAccReconApprovalRequestCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnCancelBankAccReconApprovalRequest'));
    end;

    procedure RunWorkflowOnSendBankAccReconForApprovalCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnSendBankAccReconForApproval'));
    end;

    // Restriction management

    local procedure RestrictBankAccRecon(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
        if BankAccRecon.IsTemporary() then
            exit;
        if BankAccRecon."SDGApproval Status" <> BankAccRecon."SDGApproval Status"::Open then
            exit;
        if IsBankAccReconApprovalsWorkflowEnabled(BankAccRecon) then
            RecordRestrictionMgt.RestrictRecordUsage(BankAccRecon, RestrictBankAccReconUsageDetailsTxt);
    end;

    // Workflow handlers

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', true, true)]
    procedure AddEventToLibrary()
    begin
        WorkflowEventHandling.AddEventToLibrary(RunWorkflowOnSendBankAccReconForApprovalCode,
            Database::"Bank Acc. Reconciliation", BankAccReconSendForApprovalEventDescTxt, 0, false);
        WorkflowEventHandling.AddEventToLibrary(RunWorkflowOnCancelBankAccReconApprovalRequestCode,
            Database::"Bank Acc. Reconciliation", BankAccReconApprovalRequestCancelEventDescTxt, 0, false);
    end;

    // Integration events

    [IntegrationEvent(false, false)]
    procedure OnCancelBankAccReconApprovalRequest(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnSendBankAccReconForApproval(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
    end;

    procedure RunWorkflowOnCancelBankAccReconApprovalRequest(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnCancelBankAccReconApprovalRequestCode, BankAccRecon);
    end;

    procedure RunWorkflowOnSendBankAccReconForApproval(var BankAccRecon: Record "Bank Acc. Reconciliation")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnSendBankAccReconForApprovalCode, BankAccRecon);
    end;

    // Workflow template initialization

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAfterInitWorkflowTemplates', '', false, false)]
    local procedure InsertSDGBankAccReconApprovalWorkflowTemplates()
    begin
        InsertSDGBankAccReconApprovalWorkflowTemplate();
    end;

    local procedure InsertSDGBankAccReconApprovalWorkflowTemplate()
    var
        Workflow: Record Workflow;
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        Workflow.Reset();
        Workflow.SetRange(Code, 'MS-' + SDGBankAccReconApprWorkflowCodeTxt);
        Workflow.SetRange(Template, true);
        if not Workflow.IsEmpty() then
            exit;
        Workflow.Reset();
        WorkflowSetup.InsertWorkflowTemplate(Workflow, SDGBankAccReconApprWorkflowCodeTxt, SDGBankAccReconApprWorkflowDescTxt, SDGBankAccReconCategoryTxt);
        InsertSDGBankAccReconApprovalWorkflowDetails(Workflow);
        WorkflowSetup.MarkWorkflowAsTemplate(Workflow);
    end;

    local procedure InsertSDGBankAccReconApprovalWorkflowDetails(var Workflow: Record Workflow)
    var
        WorkflowStepArgument: Record "Workflow Step Argument";
        WorkflowSetup: Codeunit "Workflow Setup";
        WorkflowResponseHandling: Codeunit "Workflow Response Handling";
        BlankDateFormula: DateFormula;
        BankAccRecon: Record "Bank Acc. Reconciliation";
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
            BuildBankAccReconApprovalWorkflowEventConditions(BankAccRecon."SDGApproval Status"::Open),
            RunWorkflowOnSendBankAccReconForApprovalCode(),
            Responses,
            RunWorkflowOnCancelBankAccReconApprovalRequestCode(),
            WorkflowStepArgument, true);
    end;

    local procedure BuildBankAccReconApprovalWorkflowEventConditions(Status: Enum "Approval Status"): Text
    var
        BankAccReconCondnTxt: Label '<?xml version="1.0" encoding="utf-8" standalone="yes"?><ReportParameters><DataItems><DataItem name="Bank Acc. Reconciliation">%1</DataItem></DataItems></ReportParameters>', Locked = true;
        WorkflowSetup: Codeunit "Workflow Setup";
        BankAccRecon: Record "Bank Acc. Reconciliation";
    begin
        BankAccRecon.SetRange("SDGApproval Status", Status);
        exit(StrSubstNo(BankAccReconCondnTxt, WorkflowSetup.Encode(BankAccRecon.GetView(false))));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAddWorkflowCategoriesToLibrary', '', false, false)]
    local procedure AddWorkflowCategories()
    var
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        WorkflowSetup.InsertWorkflowCategory(SDGBankAccReconCategoryTxt, SDGBankAccReconApprWorkflowDescTxt);
    end;
}
