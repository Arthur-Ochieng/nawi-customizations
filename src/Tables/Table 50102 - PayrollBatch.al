table 50102 "SDGPayroll Batch"
{
    DataClassification = ToBeClassified;
    DrillDownPageId = "SDGPayroll Batch Process Card";
    LookupPageId = "SDGPayroll Batch Process Card";
    Caption = 'Payroll Batch';

    fields
    {
        field(1; "Payroll No."; Code[20])
        {
            Caption = 'Payroll No.';
            DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                PayBatch: Record "SDGPayroll Batch";
            begin
                PayrollSetup.Get();
                PayrollSetup.TestField("SDGPayroll Nos");
                if Rec."Payroll No." <> xRec."Payroll No." then begin
                    if not PayBatch.Get(Rec."Payroll No.") then
                        NoSeriesMgt.TestManual(PayrollSetup."SDGPayroll Nos");
                end;
            end;
        }
        field(2; "Month Code"; Code[20])
        {
            DataClassification = SystemMetadata;
            Caption = 'Month Code';
        }
        field(3; "Year Code"; Code[20])
        {
            DataClassification = SystemMetadata;
            Caption = 'Year Code';
        }
        field(4; "Approval Status"; Enum "SDGPB Approval Status")
        {
            Caption = 'Approval Status';
            DataClassification = SystemMetadata;
        }
        field(5; "Basic Pay"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Basic Pay';
            CalcFormula = Sum("SDGPayroll Master"."Basic Pay"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(6; "Gross Pay"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Gross Pay';
            CalcFormula = Sum("SDGPayroll Master"."Gross Pay"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(7; "Taxable Income"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Taxable Income';
            CalcFormula = Sum("SDGPayroll Master"."Taxable Income"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(8; "Tax Charged"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Tax Charged';
            CalcFormula = Sum("SDGPayroll Master"."Tax Charged"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(9; "Standard Relief"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Standard Relief';
            CalcFormula = Sum("SDGPayroll Master"."Standard Relief"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(10; PAYE; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'PAYE';
            CalcFormula = Sum("SDGPayroll Master"."Applied Tax"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(11; "Total Deductions"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Total Deductions';
            CalcFormula = Sum("SDGPayroll Master"."Total Deductions"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(12; "Net Pay"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Net Pay';
            CalcFormula = Sum("SDGPayroll Master"."Net Pay"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(13; "Housing Levy Employee"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Housing Levy Employee';
            CalcFormula = Sum("SDGPayroll Master"."Housing Levy Employee"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(14; "Housing Levy Employer"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Housing Levy Employer';
            CalcFormula = Sum("SDGPayroll Master"."Housing Levy Employer"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(15; "Deductible Pension"; Decimal)
        {
            FieldClass = FlowField;
            Caption = 'Deductible Pension';
            CalcFormula = Sum("SDGPayroll Master"."Deductable Pension"
                      WHERE(
                            "Month Code" = FIELD("Month Code"),
                            "Year Code" = FIELD("Year Code")));
        }
        field(16; "No. Series"; Code[20])
        {
            DataClassification = SystemMetadata;
            Caption = 'No. Series';
            TableRelation = "No. Series";
            Editable = false;
        }
        field(17; Description; Text[2000])
        {
            DataClassification = CustomerContent;
            Caption = 'Description';
        }

    }

    keys
    {
        key(PK; "Payroll No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        PayrollSetup.Get();
        if Rec."Payroll No." = '' then begin
            PayrollSetup.TestField("SDGPayroll Nos");
            Rec."No. Series" := PayrollSetup."SDGPayroll Nos";
            if NoSeriesMgt.AreRelated(PayrollSetup."SDGPayroll Nos", xRec."No. Series") then
                "No. Series" := xRec."No. Series";
            "Payroll No." := NoSeriesMgt.GetNextNo("No. Series");
        end;
    end;

    var
        PayrollSetup: Record "SDGPayroll Settings";
        NoSeriesMgt: Codeunit "No. Series";

}