pageextension 50118 "SDGBank Acc Reconciliation Ext" extends "Bank Acc. Reconciliation"
{
    PromotedActionCategories = 'New,Process.Report,Approvals';
    layout
    {
        addlast(General)
        {
            field("SDGApproval Status"; Rec."SDGApproval Status")
            {
                ApplicationArea = All;
                Caption = 'Approval Status';
                Editable = false;
                ToolTip = 'Indicates the approval status of the bank reconciliation.';
            }
        }
    }

    actions
    {
        addlast("F&unctions")
        {
            group(Approvals)
            {
                action(SendForApproval)
                {
                    Caption = 'Send For Approval';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    Enabled = ((Rec."SDGApproval Status" = Rec."SDGApproval Status"::Open) or (Rec."SDGApproval Status" = Rec."SDGApproval Status"::Created));
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    PromotedCategory = Category4;
                    trigger OnAction()
                    var
                        Text001: Label 'Are you sure you want to Send document %1 for approval?';
                    begin
                        if Confirm(Text001, false, Rec."Statement No.") = true then begin
                            IF ApprovalsMgmt.CheckBankAccReconApprovalsWorkflowEnabled(Rec) THEN begin
                                ApprovalsMgmt.OnSendBankAccReconForApproval(Rec);
                                CurrPage.Close();
                            end;
                        end;
                    end;
                }
                action(CancelApprovalRequest)
                {
                    Caption = 'Cancel Approval Request';
                    Image = CancelApprovalRequest;
                    Promoted = true;
                    PromotedIsBig = true;
                    //Enabled = (Rec."SDGApproval Status" = Rec."SDGApproval Status"::"Pending Approval");
                    ApplicationArea = All;
                    PromotedCategory = Category4;
                    trigger OnAction()
                    var
                        Text001: Label 'Are you sure you want to cancel approval for document %1?';
                    begin
                        if Confirm(Text001, false, Rec."Statement No.") = true then
                            ApprovalsMgmt.OnCancelBankAccReconApprovalRequest(Rec);
                    end;
                }
                action("Approval Entries")
                {
                    Image = Approvals;
                    Promoted = true;
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    PromotedCategory = Category4;
                    trigger OnAction()
                    var
                        DocType: Enum "Approval Document Type";
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        //ApprovalEntries.Setfilters2(DATABASE::"Bank Acc. Reconciliation", DocType::"Bank Acc. Reconciliation", Rec."Statement No.");
                        //ApprovalEntries.Run;
                        ApprovalsMgmt.OpenApprovalEntriesPage(Rec.RecordId);
                    end;
                }
            }

        }
        modify(Post)
        {
            Enabled = (Rec."SDGApproval Status" = Rec."SDGApproval Status"::Approved);
        }
    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."SDGApproval Status" := Rec."SDGApproval Status"::Open;
    end;

    trigger OnOpenPage()
    begin
        MapCorrectStatus();
    end;

    var
        ApprovalsMgmt: Codeunit "SDG BankAccRecon Workflow";

    local procedure MapCorrectStatus()
    var
        AppEntries: Record "Approval Entry";
    begin
        AppEntries.Reset();
        AppEntries.SetRange("Table ID", DATABASE::"Bank Acc. Reconciliation");
        AppEntries.SetRange("Document Type", AppEntries."Document Type"::"Bank Acc. Reconciliation");
        AppEntries.SetRange("Document No.", Rec."Statement No.");
        if AppEntries.FindLast() then begin
            if (AppEntries.Status = AppEntries.Status::Approved) and (Rec."SDGApproval Status" <> Rec."SDGApproval Status"::Approved) then
                Rec."SDGApproval Status" := Rec."SDGApproval Status"::Approved;
            Rec.Modify();
        end;
    end;
}