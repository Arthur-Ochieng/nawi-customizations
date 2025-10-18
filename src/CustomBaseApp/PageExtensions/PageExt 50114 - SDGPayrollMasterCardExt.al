pageextension 50114 "SDGPayroll Master Card Ext" extends "SDGPayroll Master Card"
{
    layout
    {
        modify("Standard Relief")
        {
            Visible = false;
        }
        // addafter("Standard Relief")
        // {
        //     field("SDG Standard Relief"; StdRelief)
        //     {
        //         ApplicationArea = Basic, Suite;
        //         DecimalPlaces = 0 : 4;
        //         Caption = 'Standard Relief';
        //         ToolTip = 'The amount of standard relief applied to the employee salary.';
        //     }
        // }
        // addafter("Net Pay")
        // {
        //     field("SDG Housing Levy EE"; Rec."Housing Levy Employee")
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'Housing Levy Employee';
        //         ToolTip = 'The amount of Housing Levy deducted from the employee salary.';
        //     }
        //     field("SDG Housing Levy ER"; Rec."Housing Levy Employer")
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'Housing Levy Employer';
        //         ToolTip = 'The amount of Housing Levy deducted from the employer salary.';
        //     }
        //     field("SDG NHIF"; Rec."NHIF Amount")
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'NHIF';
        //         ToolTip = 'The amount of NHIF deducted from the salary.';
        //     }
        //     field("SDG NSSF"; Rec."NSSF Amount")
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'NSSF';
        //         Visible = false;
        //         ToolTip = 'The amount of NSSF deducted from the employee salary.';
        //     }
        //     field("SDG NSSF Tier 1"; NSSFTier1)
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'NSSF Tier 1';
        //     }
        //     field("SDG NSSF Tier 2"; NSSFTier2)
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'NSSF Tier 2';
        //     }
        // }
        modify(Saccos)
        {
            Visible = false;
        }
        modify("Fixed TAX Relief")
        {
            Visible = false;
        }
        // addafter("SDG NSSF Tier 2")
        // {
        //     field("NSSF Employee"; NSSFTier1)
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'NSSF Employee';
        //     }
        //     field("NSSF Employer"; NSSFTier2)
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'NSSF Employer';
        //     }
        // }
    }

    trigger OnOpenPage()
    begin
        NSSFTier1 := 0;
        NSSFTier2 := 0;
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
        NSSFTier1, NSSFTier2, StdRelief : Decimal;
}