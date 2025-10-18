codeunit 50123 "SDGWorkflowUserGroupHandler"
{
    // This codeunit handles the workflow user group approval functionality
    // It updates the approval entry status when a user from a workflow user group approves a record

    // Helper function to activate the next approval sequence
    procedure ActivateNextApprovalSequence(ApprovalEntry: Record "Approval Entry"): Boolean
    var
        NextApprovalEntries: Record "Approval Entry";
        HigherStageExists: Boolean;
    begin
        HigherStageExists := false;

        // Find approval entries in Created status
        NextApprovalEntries.Reset();
        NextApprovalEntries.SetRange("Table ID", ApprovalEntry."Table ID");
        NextApprovalEntries.SetRange("Document No.", ApprovalEntry."Document No.");
        NextApprovalEntries.SetRange(Status, NextApprovalEntries.Status::Created);

        if NextApprovalEntries.FindSet() then begin
            HigherStageExists := true;
            repeat
                // Set the status to Open to make them visible to approvers
                NextApprovalEntries.Status := NextApprovalEntries.Status::Open;
            //NextApprovalEntries.Modify();
            until NextApprovalEntries.Next() = 0;
        end;

        exit(HigherStageExists);
    end;
}