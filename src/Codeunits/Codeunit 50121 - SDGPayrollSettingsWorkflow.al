codeunit 50121 "SDG Payroll Settings Workflow"
{
    Permissions = TableData "Approval Entry" = rimd,
                  TableData "Document Attachment" = rimd;

    trigger OnRun()
    begin
    end;

    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        PendingApprovalMsg: Label 'An approval request has been sent.';
        PendingSettingsApprovalExistsErr: Label 'An approval request already exists for these payroll settings.';
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
        WorkflowManagement: Codeunit "Workflow Management";
        NoWorkflowEnabledErr: Label 'No approval workflow for this record type is enabled.';
        ApprovalReqCanceledMsg: Label 'The approval request for the selected record has been canceled.';
        PayrollSettingsSendForApprovalEventDescTxt: Label 'Approval of Payroll Settings is requested.';
        PayrollSettingsApprovalRequestCancelEventDescTxt: Label 'An approval request for Payroll Settings is canceled.';
        RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
        RestrictSettingsUsageDetailsTxt: Label 'The restriction was imposed because the Payroll Settings require approval.';
        MandatoryAttachmentCommentMsg: Label 'Attachments and Approval Comments are required before sending Document for Approval';
        SDGPayrollSettingsApprWorkflowCodeTxt: Label 'SDGPAYSETTINGS', Locked = true;
        SDGPayrollSettingsApprWorkflowDescTxt: Label 'SDG Payroll Settings Approval Workflow';
        SDGPayrollSettingsCategoryTxt: Label 'SDGPAYROLLSETTINGS', Locked = true;

    // Payroll Settings Workflow Functions

    procedure ApprovePayrollSettingsRequest(PayrollSettings: Record "SDGPayroll Settings")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, PayrollSettings.RecordId) then
            ApprovalsMgmt.ApproveRecordApprovalRequest(PayrollSettings.RecordId);
    end;

    procedure CheckPayrollSettingsApprovalsWorkflowEnabled(var PayrollSettings: Record "SDGPayroll Settings"): Boolean
    begin
        if not WorkflowManagement.CanExecuteWorkflow(PayrollSettings, RunWorkflowOnSendPayrollSettingsForApprovalCode) then
            Error(NoWorkflowEnabledErr);
        exit(true);
    end;

    procedure DelegatePayrollSettingsRequest(PayrollSettings: Record "SDGPayroll Settings")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, PayrollSettings.RecordId) then
            ApprovalsMgmt.DelegateRecordApprovalRequest(PayrollSettings.RecordId);
    end;

    procedure IsPayrollSettingsApprovalsWorkflowEnabled(var PayrollSettings: Record "SDGPayroll Settings"): Boolean
    begin
        exit(WorkflowManagement.CanExecuteWorkflow(PayrollSettings, RunWorkflowOnSendPayrollSettingsForApprovalCode));
    end;

    procedure RejectPayrollSettingsRequest(PayrollSettings: Record "SDGPayroll Settings")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if ApprovalsMgmt.FindOpenApprovalEntryForCurrUser(ApprovalEntry, PayrollSettings.RecordId) then
            ApprovalsMgmt.RejectRecordApprovalRequest(PayrollSettings.RecordId);
    end;

    procedure ShowPayrollSettingsApprovalEntries(var PayrollSettings: Record "SDGPayroll Settings")
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        ApprovalEntry.SetFilter("Table ID", '%1', Database::"SDGPayroll Settings");
        ApprovalEntry.SetFilter("Record ID to Approve", '%1', PayrollSettings.RecordId);
        ApprovalEntry.SetRange("Related to Change", false);
        Page.Run(Page::"Approval Entries", ApprovalEntry);
    end;

    procedure TryCancelPayrollSettingsApprovalRequest(var PayrollSettings: Record "SDGPayroll Settings")
    var
        WorkflowWebhookManagement: Codeunit "Workflow Webhook Management";
    begin
        if ApprovalsMgmt.CanCancelApprovalForRecord(PayrollSettings.RecordId) = false then
            Error('Approval request for payroll settings %1 can only be cancelled by the sender or approval administrator', PayrollSettings."Code");
        OnCancelPayrollSettingsApprovalRequest(PayrollSettings);
        RunWorkflowOnCancelPayrollSettingsApprovalRequest(PayrollSettings);
        WorkflowWebhookManagement.FindAndCancel(PayrollSettings.RecordId);
        // Message(ApprovalReqCanceledMsg);
    end;

    procedure TrySendPayrollSettingsApprovalRequest(var PayrollSettings: Record "SDGPayroll Settings")
    begin
        CheckPayrollSettingsApprovalsWorkflowEnabled(PayrollSettings);
        if ApprovalsMgmt.HasOpenApprovalEntries(PayrollSettings.RecordId) then
            Error(PendingSettingsApprovalExistsErr);
        ValidatePayrollSettingsForApproval(PayrollSettings);
        OnSendPayrollSettingsForApproval(PayrollSettings);
        RunWorkflowOnSendPayrollSettingsForApproval(PayrollSettings);
        // Message(PendingApprovalMsg);
    end;

    local procedure ValidatePayrollSettingsForApproval(var PayrollSettings: Record "SDGPayroll Settings")
    var
        DocumentAttachment: Record "Document Attachment";
        ApprovalCommentLine: Record "Approval Comment Line";
        MandatoryItemMissing: Boolean;
    begin
        MandatoryItemMissing := false;
        DocumentAttachment.SetRange("Table ID", Database::"SDGPayroll Settings");
        DocumentAttachment.SetRange("No.", PayrollSettings."Code");
        if not DocumentAttachment.FindFirst() then
            MandatoryItemMissing := true;
        ApprovalCommentLine.SetRange("Table ID", Database::"SDGPayroll Settings");
        ApprovalCommentLine.SetRange("Record ID to Approve", PayrollSettings.RecordId);
        if not ApprovalCommentLine.FindFirst() then
            MandatoryItemMissing := true;
        if MandatoryItemMissing then
            Error(MandatoryAttachmentCommentMsg);
    end;

    // Helper functions for attachments and comments

    procedure AddPayrollSettingsApprovalComments(var PayrollSettings: Record "SDGPayroll Settings")
    begin
        ApprovalsMgmt.GetApprovalComment(PayrollSettings);
    end;

    procedure AddPayrollSettingsAttachments(var PayrollSettings: Record "SDGPayroll Settings")
    var
        DocumentAttachmentDetails: Page "Document Attachment Details";
        RecRef: RecordRef;
    begin
        RecRef.GetTable(PayrollSettings);
        DocumentAttachmentDetails.OpenForRecRef(RecRef);
        DocumentAttachmentDetails.RunModal();
    end;

    // Workflow code functions

    procedure RunWorkflowOnCancelPayrollSettingsApprovalRequestCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnCancelPayrollSettingsApprovalRequest'));
    end;

    procedure RunWorkflowOnSendPayrollSettingsForApprovalCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnSendPayrollSettingsForApproval'));
    end;

    // Restriction management

    local procedure RestrictPayrollSettings(var PayrollSettings: Record "SDGPayroll Settings")
    begin
        if PayrollSettings.IsTemporary() then
            exit;
        // if PayrollSettings."Approval Status" <> PayrollSettings."Approval Status"::Open then
        //     exit;
        if IsPayrollSettingsApprovalsWorkflowEnabled(PayrollSettings) then
            RecordRestrictionMgt.RestrictRecordUsage(PayrollSettings, RestrictSettingsUsageDetailsTxt);
    end;

    // Workflow handlers

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', true, true)]
    procedure AddEventToLibrary()
    begin
        WorkflowEventHandling.AddEventToLibrary(RunWorkflowOnSendPayrollSettingsForApprovalCode,
            Database::"SDGPayroll Settings", PayrollSettingsSendForApprovalEventDescTxt, 0, false);
        WorkflowEventHandling.AddEventToLibrary(RunWorkflowOnCancelPayrollSettingsApprovalRequestCode,
            Database::"SDGPayroll Settings", PayrollSettingsApprovalRequestCancelEventDescTxt, 0, false);
    end;

    // Integration events

    [IntegrationEvent(false, false)]
    procedure OnCancelPayrollSettingsApprovalRequest(var PayrollSettings: Record "SDGPayroll Settings")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnSendPayrollSettingsForApproval(var PayrollSettings: Record "SDGPayroll Settings")
    begin
    end;

    procedure RunWorkflowOnCancelPayrollSettingsApprovalRequest(var PayrollSettings: Record "SDGPayroll Settings")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnCancelPayrollSettingsApprovalRequestCode, PayrollSettings);
    end;

    procedure RunWorkflowOnSendPayrollSettingsForApproval(var PayrollSettings: Record "SDGPayroll Settings")
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnSendPayrollSettingsForApprovalCode, PayrollSettings);
    end;

    // Workflow template initialization

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAfterInitWorkflowTemplates', '', false, false)]
    local procedure InsertSDGPayrollSettingsApprovalWorkflowTemplates()
    begin
        InsertSDGPayrollSettingsApprovalWorkflowTemplate();
    end;

    local procedure InsertSDGPayrollSettingsApprovalWorkflowTemplate()
    var
        Workflow: Record Workflow;
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        Workflow.Reset();
        Workflow.SetRange(Code, 'MS-' + SDGPayrollSettingsApprWorkflowCodeTxt);
        Workflow.SetRange(Template, true);
        if not Workflow.IsEmpty() then
            exit;
        Workflow.Reset();
        WorkflowSetup.InsertWorkflowTemplate(Workflow, SDGPayrollSettingsApprWorkflowCodeTxt, SDGPayrollSettingsApprWorkflowDescTxt, SDGPayrollSettingsCategoryTxt);
        InsertSDGPayrollSettingsApprovalWorkflowDetails(Workflow);
        WorkflowSetup.MarkWorkflowAsTemplate(Workflow);
    end;

    local procedure InsertSDGPayrollSettingsApprovalWorkflowDetails(var Workflow: Record Workflow)
    var
        WorkflowStepArgument: Record "Workflow Step Argument";
        WorkflowSetup: Codeunit "Workflow Setup";
        WorkflowResponseHandling: Codeunit "Workflow Response Handling";
        BlankDateFormula: DateFormula;
        PayrollSettings: Record "SDGPayroll Settings";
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
        // WorkflowSetup.InsertDocApprovalWorkflowSteps(Workflow,
        //     BuildPayrollSettingsApprovalWorkflowEventConditions(PayrollSettings."Approval Status"::Open),
        //     RunWorkflowOnSendPayrollSettingsForApprovalCode(),
        //     Responses,
        //     RunWorkflowOnCancelPayrollSettingsApprovalRequestCode(),
        //     WorkflowStepArgument, true);
    end;

    local procedure BuildPayrollSettingsApprovalWorkflowEventConditions(Status: Enum "Approval Status"): Text
    var
        SettingsCondnTxt: Label '<?xml version="1.0" encoding="utf-8" standalone="yes"?><ReportParameters><DataItems><DataItem name="Payroll Settings">%1</DataItem></DataItems></ReportParameters>', Locked = true;
        WorkflowSetup: Codeunit "Workflow Setup";
        PayrollSettings: Record "SDGPayroll Settings";
    begin
        //PayrollSettings.SetRange("Approval Status", Status);
        exit(StrSubstNo(SettingsCondnTxt, WorkflowSetup.Encode(PayrollSettings.GetView(false))));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAddWorkflowCategoriesToLibrary', '', false, false)]
    local procedure AddWorkflowCategories()
    var
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        WorkflowSetup.InsertWorkflowCategory(SDGPayrollSettingsCategoryTxt, SDGPayrollSettingsApprWorkflowDescTxt);
    end;
}
