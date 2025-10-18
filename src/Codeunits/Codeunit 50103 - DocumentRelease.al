// codeunit 50103 "SDGDocument Release"
// {
//     // Payroll Settings
//     procedure PayrollSetRelease(var PayAppr: Record "SDGPayroll Settings")
//     begin
//         PayAppr."SDGApproval Status" := PayAppr."SDGApproval Status"::Released;
//         PayAppr.Modify();
//     end;

//     procedure PayrollSetReopen(var PayAppr: Record "SDGPayroll Settings")
//     begin
//         PayAppr."SDGApproval Status" := PayAppr."SDGApproval Status"::Open;
//         PayAppr.Modify();
//     end;

//     // Payroll Batch
//     procedure PayrollBatchRelease(var PayBatch: Record "SDGPayroll Batch")
//     begin
//         PayBatch."Approval Status" := PayBatch."Approval Status"::Released;
//         PayBatch.Modify();
//     end;

//     procedure PayrollBatchReopen(var PayBatch: Record "SDGPayroll Batch")
//     begin
//         PayBatch."Approval Status" := PayBatch."Approval Status"::Open;
//         PayBatch.Modify();
//     end;

//     // Bank Reconciliation
//     procedure BankReconRelease(var BankRecon: Record "Bank Acc. Reconciliation")
//     begin
//         BankRecon."SDGApproval Status" := BankRecon."SDGApproval Status"::Released;
//         BankRecon.Modify();
//     end;

//     procedure BankReconReopen(var BankRecon: Record "Bank Acc. Reconciliation")
//     begin
//         BankRecon."SDGApproval Status" := BankRecon."SDGApproval Status"::Open;
//         BankRecon.Modify();
//     end;
// }