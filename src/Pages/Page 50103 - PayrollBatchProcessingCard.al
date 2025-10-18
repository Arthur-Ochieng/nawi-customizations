page 50103 "SDGPayroll Batch Process Card"
{
    Caption = 'Payroll Batch Processing Card';
    PageType = Card;
    ApplicationArea = All;
    PromotedActionCategories = 'New,Process,Report,Approvals,Payroll,Processing,View Payroll Master,View Payroll Journals ';
    UsageCategory = Administration;
    SourceTable = "SDGPayroll Batch";

    layout
    {
        area(Content)
        {
            group("Batch Processing")
            {
                field("Payroll No."; Rec."Payroll No.")
                {
                    ToolTip = 'Specifies the value of the Payroll No. field.', Comment = '%';
                    Editable = false;
                }
                field("Year Code"; Rec."Year Code")
                {
                    ToolTip = 'Specifies the value of the Year Code field.', Comment = '%';
                }
                field("Month Code"; Rec."Month Code")
                {
                    ToolTip = 'Specifies the value of the Month Code field.', Comment = '%';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                    MultiLine = true;
                }
                field("Basic Pay"; Rec."Basic Pay")
                {
                    ToolTip = 'Specifies the value of the Basic Pay field.', Comment = '%';
                    Editable = false;
                }
                field("Gross Pay"; Rec."Gross Pay")
                {
                    ToolTip = 'Specifies the value of the Gross Pay field.', Comment = '%';
                    Editable = false;
                }
                field("Net Pay"; Rec."Net Pay")
                {
                    ToolTip = 'Specifies the value of the Net Pay field.', Comment = '%';
                    Editable = false;
                }
                field(PAYE; Rec.PAYE)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the PAYE field.', Comment = '%';
                }
                field("Taxable Income"; Rec."Taxable Income")
                {
                    ToolTip = 'Specifies the value of the Taxable Income field.', Comment = '%';
                    Editable = false;
                }
                field("Tax Charged"; Rec."Tax Charged")
                {
                    ToolTip = 'Specifies the value of the Tex Charged field.', Comment = '%';
                    Editable = false;
                }
                field("Housing Levy Employee"; Rec."Housing Levy Employee")
                {
                    ToolTip = 'Specifies the value of the Housing Levy Employee field.', Comment = '%';
                    Editable = false;
                }
                field("Housing Levy Employer"; Rec."Housing Levy Employer")
                {
                    ToolTip = 'Specifies the value of the Housing Levy Employer field.', Comment = '%';
                    Editable = false;
                }
                field("Deductible Pension"; Rec."Deductible Pension")
                {
                    ToolTip = 'Specifies the value of the Deductible Pension field.', Comment = '%';
                    Editable = false;
                }
                field("Standard Relief"; Rec."Standard Relief")
                {
                    ToolTip = 'Specifies the value of the Standard Relief field.', Comment = '%';
                    Editable = false;
                }
                field("Total Deductions"; Rec."Total Deductions")
                {
                    ToolTip = 'Specifies the value of the Total Deductions field.', Comment = '%';
                    Editable = false;
                }
                field("Approval Status"; Rec."Approval Status")
                {
                    ToolTip = 'Specifies the value of the Approval Status field.', Comment = '%';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            group(Approvals)
            {
                action(SendForApproval)
                {
                    Caption = 'Send For Approval';
                    Image = SendApprovalRequest;
                    Promoted = true;
                    Enabled = ((Rec."Approval Status" = Rec."Approval Status"::Open));
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    PromotedCategory = Category4;
                    trigger OnAction()
                    var
                        Text001: Label 'Are you sure you want to Send document %1 for approval?';
                    begin
                        if not Confirm(Text001, false, Rec."Payroll No.") then
                            exit;
                        // Message('Sending document %1 for approval...', Rec."Payroll No.");
                        // Message('ApprovalsMgmt.CheckPayrollBatchApprovalsWorkflowEnabled(%1).', ApprovalsMgmt.CheckPayrollBatchApprovalsWorkflowEnabled(Rec));
                        if ApprovalMgmt.CheckPayrollBatchApprovalsWorkflowEnabled(Rec) then begin
                            ApprovalMgmt.OnSendPayrollBatchForApproval(Rec);
                            // CurrPage.Close();
                            //end;
                        end;
                    end;
                }
                action(CancelApprovalRequest)
                {
                    Caption = 'Cancel Approval Request';
                    Image = CancelApprovalRequest;
                    Promoted = true;
                    PromotedIsBig = true;
                    Enabled = (Rec."Approval Status" = Rec."Approval Status"::"Pending Approval");
                    ApplicationArea = All;
                    PromotedCategory = Category4;
                    trigger OnAction()
                    var
                        Text001: Label 'Are you sure you want to cancel approval for document %1?';
                    begin
                        if Confirm(Text001, false, Rec."Payroll No.") = true then
                            ApprovalMgmt.OnCancelPayrollBatchApprovalRequest(Rec);
                    end;
                }
                action("Approval Entries")
                {
                    Image = Approvals;
                    Promoted = true;
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    PromotedCategory = Category4;
                    // Visible = false;
                    trigger OnAction()
                    var
                        DocType: Enum "Approval Document Type";
                        ApprovalEntries: Page "Approval Entries";
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        //ApprovalEntries.Setfilters2(DATABASE::"SDGPayroll Batch", DocType::"Payroll Batch", Rec."Payroll No.");
                        //ApprovalEntries.Run;

                        ApprovalsMgmt.OpenApprovalEntriesPage(Rec.RecordId);
                    end;
                }
                action("Release Payroll")
                {
                    ApplicationArea = All;
                    Image = ReleaseDoc;
                    Promoted = true;
                    PromotedCategory = Category6;
                    PromotedIsBig = true;
                    Enabled = Rec."Approval Status" = Rec."Approval Status"::Approved;
                    trigger OnAction();
                    var
                        MyDialog: Dialog;
                        MyNext: Integer;
                        PayrollControl: Record "SDGPayroll Control";
                        Text0000: Text;
                    begin
                        Text0000 := 'Your configuration uses general journals for this function';
                        PayrollControl.Reset();
                        PayrollControl.Init();
                        PayrollControl.SetRange("Year Code", Rec."Year Code");
                        PayrollControl.SetRange("Month Code", Rec."Month Code");
                        PayrollControl.SetRange(Status, PayrollControl.Status::Open);
                        PayrollControl.FindFirst();
                        Message(Text0000);
                    end;
                }
                action("Reopen Payroll")
                {
                    ApplicationArea = All;
                    Image = ReopenPeriod;
                    Promoted = true;
                    PromotedCategory = Category6;
                    PromotedIsBig = true;
                    Enabled = Rec."Approval Status" = Rec."Approval Status"::Approved;
                    trigger OnAction();
                    var
                        MyDialog: Dialog;
                        MyNext: Integer;
                        PayrollControl: Record "SDGPayroll Control";
                        Text0000: Text;// ENU = 'Your configuration uses general journals for this function';
                    begin
                        Text0000 := 'Your configuration uses general journals for this function';
                        PayrollControl.Reset();
                        PayrollControl.Init();
                        PayrollControl.SetRange("Year Code", Rec."Year Code");
                        PayrollControl.SetRange("Month Code", Rec."Month Code");
                        PayrollControl.SetRange(Status, PayrollControl.Status::Released);
                        PayrollControl.FindFirst();
                        Message(Text0000);
                    end;
                }
                action("Post Payroll")
                {
                    Promoted = true;
                    PromotedCategory = Category6;
                    PromotedIsBig = true;
                    ApplicationArea = All;
                    Image = PostDocument;
                    Enabled = Rec."Approval Status" = Rec."Approval Status"::Approved;
                    trigger OnAction();
                    var
                        MyDialog: Dialog;
                        MyNext: Integer;
                        Text0000: Text;
                        PayrollControl: Record "SDGPayroll Control";
                        PayrollControl1: Record "SDGPayroll Control";

                        Question: Text;
                        Answer: Boolean;
                        CustomerNo: Integer;
                        Text000: Label 'Exit without saving changes to customer %1?';
                        Text001: Label 'You selected %1.';
                        TextClose: Label 'Closing Payroll';
                        PayrollClose: Codeunit "SDGPayroll Closing";
                    begin
                        Text0000 := 'Are you sure you want to close payroll ? this process cannot be reversed, contact Software Dynamics to perform systems back-ups first. Are you still sure ?';
                        PayrollControl.Reset();
                        PayrollControl.Init();
                        PayrollControl.SetRange("Year Code", Rec."Year Code");
                        PayrollControl.SetRange("Month Code", Rec."Month Code");
                        PayrollControl.SetRange(Status, PayrollControl.Status::Closed);
                        if (PayrollControl.IsEmpty) then begin

                            Question := Text0000;
                            Answer := Dialog.CONFIRM(Question, TRUE);
                            if (Answer = true) then begin
                                MyNext := 0;
                                MyDialog.OPEN(TextClose, MyNext);
                                PayrollClose.ActivateClosePayroll(Rec."Month Code", Rec."Year Code");
                                PayrollControl1.Reset();
                                PayrollControl1.Init();
                                PayrollControl1."Year Code" := Rec."Year Code";
                                PayrollControl1."Month Code" := Rec."Month Code";
                                PayrollControl1.Status := PayrollControl.Status::Closed;
                                PayrollControl1.Insert();
                                Commit();
                                Sleep(1000);
                                MyDialog.Close();
                                Message('Successfully closed');
                            end
                        end
                    end;
                }
            }
        }
        area(Navigation)
        {
            action("Process Payroll")
            {
                ApplicationArea = All;
                Image = Process;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PayrollEvents: Codeunit "SDGPayroll Events";
                    PayrollSetup: Record "SDGPayroll Settings";
                    PayrollBatch: Record "SDGPayroll Batch";
                    Text000: Text;// TextConst ENU = 'Processing Payroll from 0 to 100 @1@@@@@';
                    Text0000: Text;// TextConst ENU = 'Payroll Already Closed';
                    MyDialog: Dialog;
                    MyNext: Integer;
                    PayrollControl: Record "SDGPayroll Control";
                begin
                    Text000 := 'Processing Payroll from 0 to 100 @1@@@@@';
                    Text0000 := 'Payroll Already Closed';
                    // Get the payroll setup
                    if not PayrollSetup.Get() then
                        Error(Error101);
                    PayrollControl.Reset();
                    PayrollControl.Init();
                    PayrollControl.SetRange("Year Code", Rec."Year Code");
                    PayrollControl.SetRange("Month Code", Rec."Month Code");
                    PayrollControl.SetRange(Status, PayrollControl.Status::Closed);
                    if (PayrollControl.IsEmpty) then begin
                        MyNext := 0;
                        MyDialog.OPEN(Text000, MyNext);
                        PayrollBatch.Reset();
                        PayrollBatch.SetRange("Year Code", Rec."Year Code");
                        PayrollBatch.SetRange("Month Code", Rec."Month Code");
                        PayrollBatch.FindFirst();

                        PayrollEvents.CalcStaffLoans(Rec."Month Code", Rec."Year Code");
                        PayrollEvents.InitializePayroll(Rec."Month Code", Rec."Year Code");
                        PayrollEvents.InitialCalc(Rec."Month Code", Rec."Year Code");
                        PayrollEvents.CalcPaye(Rec."Month Code", Rec."Year Code");
                        PayrollEvents.CalcPayrollMaster(Rec."Month Code", Rec."Year Code");
                        if (PayrollSetup."Is NGO" = false) then begin
                            PayrollEvents.PreparePayrollJournals(Rec."Month Code", Rec."Year Code");
                        end;
                        PayrollEvents.PreparePayrollMasterCashBenefits(Rec."Month Code", Rec."Year Code");
                        PayrollEvents.PreparePayrollMasterDeductions(Rec."Month Code", Rec."Year Code");
                        PayrollEvents.PreparePayrollMasterNonCashBenefits(Rec."Month Code", Rec."Year Code");
                        Sleep(1000);
                        MyDialog.Close();
                        Message('Successfully processed, navigate to payroll master to verify');
                    end
                    else BEGIN
                        MyNext := 0;
                        MyDialog.OPEN(Text0000, MyNext);
                        Sleep(100);
                        MyDialog.Close();
                    end;
                end;
            }
            action("Process Journals")
            {
                ApplicationArea = All;
                Image = Journals;
                Enabled = Rec."Approval Status" = Rec."Approval Status"::Approved;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PayrollEvents: Codeunit "SDGPayroll Events";
                    PayrollSettingsRec: Record "SDGPayroll Settings";
                begin
                    // PayrollSettingsRec.Reset();
                    // PayrollSettingsRec.Init();
                    // PayrollSettingsRec.SetRange("Year Code", Rec."Year Code");
                    // PayrollSettingsRec.SetRange("Month Code", Rec."Month Code");
                    // PayrollSettingsRec.FindFirst();
                    if not PayrollSettingsRec.Get() then
                        Error(Error101);
                    if (PayrollSettingsRec."Is NGO" = true) then begin
                        PayrollEvents.PreparePayrollJournalsWithCostAllocations(Rec."Month Code", Rec."Year Code");
                    end;
                end;
            }
            action("Process Payslips")
            {
                Image = PaymentDays;
                ApplicationArea = All;
                Enabled = Rec."Approval Status" = Rec."Approval Status"::Approved;
                Caption = 'Process Payslips';
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PayrollEvents: Codeunit "SDGPayroll Events";
                begin
                    PayrollEvents.PreparePayrollPayslip(Rec."Month Code", Rec."Year Code");
                end;
            }
            action("Deep Clean")
            {
                Image = Completed;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Category5;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PayrollMasterrRec: Record "SDGPayroll Master";
                begin
                    PayrollMasterrRec.Reset();
                    PayrollMasterrRec.Init();
                    PayrollMasterrRec.SetRange("Year Code", Rec."Year Code");
                    PayrollMasterrRec.SetRange("Month Code", Rec."Month Code");
                    PayrollMasterrRec.DeleteAll();
                end;
            }
            action("View Payroll Master")
            {
                ApplicationArea = All;
                Image = ViewCheck;
                Promoted = true;
                PromotedCategory = Category7;
                PromotedIsBig = true;
                RunObject = Page "SDGPayroll Master";
                RunPageLink = "Year Code" = field("Year Code"), "Month Code" = field("Month Code");
            }
            action("View Payroll Journals")
            {
                ApplicationArea = All;
                Image = CheckJournal;
                Promoted = true;
                PromotedCategory = Category8;
                PromotedIsBig = true;
                Enabled = Rec."Approval Status" = Rec."Approval Status"::Approved;
                trigger OnAction()
                var
                    RunningDate: Date;
                    Month, Year : Integer;
                    GenJournal: Page "General Journal";
                    PaySettings: Record "SDGPayroll Settings";
                    GenLine: Record "Gen. Journal Line";
                    Error101: Label 'Kindly setup the payroll settings before proceeding';
                begin
                    Evaluate(Month, Rec."Month Code");
                    Evaluate(Year, Rec."Year Code");
                    RunningDate := DMY2Date(1, Month, Year);
                    if not PaySettings.Get() then
                        Error(Error101);

                    GenLine.Reset();
                    GenLine.SetRange("Journal Template Name", PaySettings."SDGJournal Template Name");
                    GenLine.SetRange("Posting Date", RunningDate);
                    Page.Run(Page::"General Journal", GenLine);
                end;
            }
            action(Approve)
            {
                ApplicationArea = Suite;
                Caption = 'Approve';
                Image = Approve;
                Scope = Repeater;
                ToolTip = 'Approve the requested changes.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Visible = OpenApprovalEntriesExistForCurrUser;
                trigger OnAction()
                begin
                    ApprovalsMgmt.ApproveRecordApprovalRequest(Rec.RecordId);
                    CurrPage.Close();
                end;
            }
            action(Reject)
            {
                ApplicationArea = Suite;
                Caption = 'Reject';
                Image = Reject;
                Scope = Repeater;
                ToolTip = 'Reject the approval request.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Visible = OpenApprovalEntriesExistForCurrUser;
                trigger OnAction()
                begin
                    ApprovalsMgmt.RejectRecordApprovalRequest(Rec.RecordId);
                    CurrPage.Close();
                end;
            }
            action(Delegate)
            {
                ApplicationArea = Suite;
                Caption = 'Delegate';
                Image = Delegate;
                Scope = Repeater;
                ToolTip = 'Delegate the approval to a substitute approver.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Visible = OpenApprovalEntriesExistForCurrUser;
                trigger OnAction()
                begin
                    ApprovalsMgmt.DelegateRecordApprovalRequest(Rec.RecordId);
                    CurrPage.Close();
                end;
            }
            action(Comment)
            {
                ApplicationArea = Basic;
                Caption = 'Comments';
                Image = ViewComments;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                ToolTip = 'View or add comments for the record.';
                Visible = OpenApprovalEntriesExistForCurrUser;

                trigger OnAction()
                var
                    ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                begin
                    ApprovalsMgmt.GetApprovalComment(Rec);
                end;
            }
        }
    }
    trigger OnOpenPage()
    begin
        SetPageCtrl();
        // if Rec."Approval Status" = Rec."Approval Status"::Created then begin
        //     Rec."Approval Status" := Rec."Approval Status"::Open;
        //     //Rec.Modify();
        // end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Approval Status" := Rec."Approval Status"::Open;
    end;

    var
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        ApprovalMgmt: Codeunit "SDG Payroll Batch Workflow";
        OpenApprovalEntriesExistForCurrUser: Boolean;
        Error101: Label 'Kindly setup the payroll settings before proceeding';

    local procedure MapCorrectStatus()
    var
        AppEntries: Record "Approval Entry";
    begin
        AppEntries.Reset();
        AppEntries.SetRange("Table ID", DATABASE::"SDGPayroll Batch");
        AppEntries.SetRange("Document Type", AppEntries."Document Type"::"Payroll Batch");
        AppEntries.SetRange("Document No.", Rec."Payroll No.");
        if AppEntries.FindLast() then begin
            if (AppEntries.Status = AppEntries.Status::Approved) and (Rec."Approval Status" <> Rec."Approval Status"::Approved) then
                Rec."Approval Status" := Rec."Approval Status"::Approved;
            //Rec.Modify();
        end;
    end;

    local procedure SetPageCtrl()
    begin
        OpenApprovalEntriesExistForCurrUser := ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(Rec.RecordId);
    end;
}




