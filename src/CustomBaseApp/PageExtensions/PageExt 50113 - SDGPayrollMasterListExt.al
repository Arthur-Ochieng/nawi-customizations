pageextension 50113 "SDG Payroll Master Ext" extends "SDGPayroll Master"
{
    layout
    {
        // modify("SDG Standard Relief")
        // {
        //     Caption = 'Personal Relief';
        // }
    }

    actions
    {
    }

    trigger OnAfterGetRecord()
    begin
        NSSFTier1 := 0;
        NSSFTier2 := 0;
        StdRelief := 0;
        // NSSF
        if Rec."NSSF Amount" <= 480 then begin
            NSSFTier1 := Rec."NSSF Amount";
            NSSFTier1 := 0;
        end else begin
            NSSFTier1 := 480;
            NSSFTier2 := Rec."NSSF Amount" - NSSFTier1;
        end;
        // Standard Relief
        if Rec."Tax Charged" = 0 then
            StdRelief := 0
        else
            StdRelief := Rec."Standard Relief";
    end;

    var
        Payslip: Report "SDGPayroll Pension Report";
        NSSFTier1, NSSFTier2, StdRelief : Decimal;
        PayslipRec: Record "SDGPayroll Payslip";
        PayrollCard: Page "SDGPayroll Processing";
        NSSFRep: Report "SDGNSSF Report";
        NHIFRep: Report "SDGNHIF Report";
}