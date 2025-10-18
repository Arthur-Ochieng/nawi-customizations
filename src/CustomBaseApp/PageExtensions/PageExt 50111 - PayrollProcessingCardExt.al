pageextension 50111 "Payroll Processing Card Ext" extends "SDGPayroll Processing"
{
    layout
    {
        addlast(Content)
        {
            group("No.Series")
            {
                field("Payroll Nos"; Rec."SDGPayroll Nos")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payroll number series used for payroll processing.';
                }
            }
        }
    }
    actions
    {
        addbefore("Process Payroll")
        {
            group(Approvals)
            {
                Visible = false;
                action(SendForApproval)
                {
                    Caption = 'Send For Approval';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    Enabled = ((Rec."SDGApproval Status" = Rec."SDGApproval Status"::Open) or (Rec."SDGApproval Status" = Rec."SDGApproval Status"::Created));
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    PromotedCategory = Process;
                    Visible = false;
                    trigger OnAction()
                    var
                        Text001: Label 'Are you sure you want to Send document %1 for approval?';
                    begin
                        if Confirm(Text001, false, Rec.Code) = true then begin
                            IF ApprovalsMgmt.CheckPayrollSettingsApprovalsWorkflowEnabled(Rec) THEN begin
                                ApprovalsMgmt.OnSendPayrollSettingsForApproval(Rec);
                                // CurrPage.Close();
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
                    PromotedCategory = Process;
                    Visible = false;
                    trigger OnAction()
                    var
                        Text001: Label 'Are you sure you want to cancel approval for document %1?';
                    begin
                        if Confirm(Text001, false, Rec.Code) = true then
                            ApprovalsMgmt.OnCancelPayrollSettingsApprovalRequest(Rec);
                    end;
                }
                action("Approval Entries")
                {
                    Image = Approvals;
                    Promoted = true;
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    PromotedCategory = Process;
                    Visible = false;
                    trigger OnAction()
                    var
                        DocType: Enum "Approval Document Type";
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        //ApprovalEntries.Setfilters2(DATABASE::"Phys. Invt. Order Header", DocType::"Payroll Settings", Rec.Code);
                        //ApprovalEntries.Run;
                        ApprovalsMgmt.OpenApprovalEntriesPage(Rec.RecordId);
                    end;
                }
            }
        }
        modify("Print Payslip")
        {
            Visible = false;
        }
        modify("Release Payroll")
        {
            Visible = false;
        }
        modify("Reopen Payroll")
        {
            Visible = false;
        }
        modify("Post Payroll")
        {
            Visible = false;
        }
        modify("Process Payroll")
        {
            Visible = false;
        }
        modify("Process Journals")
        {
            Visible = false;
        }
        modify("Process Payslips")
        {
            Visible = false;
        }
        modify("Deep Clean")
        {
            Visible = false;
        }
    }

    var
        ApprovalsMgmt: Codeunit "SDG Payroll Settings Workflow";
}