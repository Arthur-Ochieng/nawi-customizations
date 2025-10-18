page 50102 "SDGPayroll Batch Process List"
{
    Caption = 'Payroll Batch Processing List';
    PageType = List;
    ApplicationArea = All;
    CardPageId = "SDGPayroll Batch Process Card";
    UsageCategory = Lists;
    SourceTable = "SDGPayroll Batch";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Payroll No."; Rec."Payroll No.")
                {
                    ToolTip = 'Specifies the value of the Payroll No. field.', Comment = '%';
                }
                field("Year Code"; Rec."Year Code")
                {
                    ToolTip = 'Specifies the value of the Year Code field.', Comment = '%';
                }
                field("Month Code"; Rec."Month Code")
                {
                    ToolTip = 'Specifies the value of the Month Code field.', Comment = '%';
                }
                field("Approval Status"; Rec."Approval Status")
                {
                    ToolTip = 'Specifies the value of the Approval Status field.', Comment = '%';
                }
                field("Basic Pay"; Rec."Basic Pay")
                {
                    ToolTip = 'Specifies the value of the Basic Pay field.', Comment = '%';
                }
                field("Gross Pay"; Rec."Gross Pay")
                {
                    ToolTip = 'Specifies the value of the Gross Pay field.', Comment = '%';
                }
                field("Net Pay"; Rec."Net Pay")
                {
                    ToolTip = 'Specifies the value of the Net Pay field.', Comment = '%';
                }
                field(PAYE; Rec.PAYE)
                {
                    ToolTip = 'Specifies the value of the PAYE field.', Comment = '%';
                }
                field("Total Deductions"; Rec."Total Deductions")
                {
                    ToolTip = 'Specifies the value of the Total Deductions field.', Comment = '%';
                }
                field("Taxable Income"; Rec."Taxable Income")
                {
                    ToolTip = 'Specifies the value of the Taxable Income field.', Comment = '%';
                }
                field("Tax Charged"; Rec."Tax Charged")
                {
                    ToolTip = 'Specifies the value of the Tex Charged field.', Comment = '%';
                }
                field("Deductible Pension"; Rec."Deductible Pension")
                {
                    ToolTip = 'Specifies the value of the Deductible Pension field.', Comment = '%';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin

                end;
            }
        }
    }
}