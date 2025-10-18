page 50101 "Payroll Processing FactBox"
{
    Caption = 'Payroll Processing';
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "SDGPayroll Master";

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Payroll No"; Rec."Payroll No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payroll number for the payroll processing.';
                    Editable = false;
                }
                field("Employee Name"; Rec."Employee Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the employee associated with this payroll.';
                    Editable = false;
                }
                field("Basic Pay"; Rec."Basic Pay")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the basic pay amount for the employee.';
                    Editable = false;
                }
                field("Gross Pay"; Rec."Gross Pay")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the gross pay amount for the employee.';
                    Editable = false;
                }
                field("Taxable Income"; Rec."Taxable Income")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the taxable income for the employee.';
                    Editable = false;
                }
                field("Tax Charged"; Rec."Tax Charged")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the tax amount charged for the employee.';
                    Editable = false;
                }
                field("Standard Relief"; Rec."Standard Relief")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the standard relief amount applicable to the employee.';
                    Editable = false;
                }
                field("PAYE"; Rec."Applied Tax")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the PAYE amount applicable to the employee.';
                    Editable = false;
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