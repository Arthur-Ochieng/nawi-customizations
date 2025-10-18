codeunit 50130 "SDG Approval Sequence Handler"
{
    // This codeunit handles the workflow approval sequence activation functionality

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    local procedure OnApproveApprovalRequest_ActivateNextSequence(var ApprovalEntry: Record "Approval Entry")
    var
        PayrollBatch: Record "SDGPayroll Batch";
        NextApprovalEntries: Record "Approval Entry";
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        RecordRestrictionMgt: Codeunit "Record Restriction Mgt.";
        RecRef: RecordRef;
    begin
        // We only care about Payroll Batch approvals
        if ApprovalEntry."Table ID" <> Database::"SDGPayroll Batch" then
            exit;

        // Check if there are any remaining Open approvals for this entry level
        NextApprovalEntries.Reset();
        NextApprovalEntries.SetRange("Table ID", ApprovalEntry."Table ID");
        NextApprovalEntries.SetRange("Document No.", ApprovalEntry."Document No.");
        NextApprovalEntries.SetRange(Status, NextApprovalEntries.Status::Open);
        NextApprovalEntries.SetFilter("Entry No.", '<>%1', ApprovalEntry."Entry No.");

        // If no more open entries at this approval level, activate next sequence
        if NextApprovalEntries.IsEmpty() then begin
            // Look for entries with Created status
            NextApprovalEntries.Reset();
            NextApprovalEntries.SetRange("Table ID", ApprovalEntry."Table ID");
            NextApprovalEntries.SetRange("Document No.", ApprovalEntry."Document No.");
            NextApprovalEntries.SetRange(Status, NextApprovalEntries.Status::Created);

            if NextApprovalEntries.FindSet() then begin
                // Found next sequence entries, activate them
                repeat
                    NextApprovalEntries.Status := NextApprovalEntries.Status::Open;
                //NextApprovalEntries.Modify();
                until NextApprovalEntries.Next() = 0;
            end else begin
                // No more sequences to activate, check if document can be approved
                if RecRef.Get(ApprovalEntry."Record ID to Approve") then begin
                    if RecRef.Number = Database::"SDGPayroll Batch" then begin
                        RecRef.SetTable(PayrollBatch);

                        // Check if there are any remaining open approvals
                        if (not ApprovalsMgmt.HasOpenApprovalEntries(PayrollBatch.RecordId)) and
                           (not ApprovalsMgmt.HasOpenOrPendingApprovalEntries(PayrollBatch.RecordId)) then begin
                            PayrollBatch."Approval Status" := PayrollBatch."Approval Status"::Approved;
                            PayrollBatch.Modify(true);
                            RecordRestrictionMgt.AllowRecordUsage(PayrollBatch);
                        end;
                    end;
                end;
            end;
        end;
    end;
}