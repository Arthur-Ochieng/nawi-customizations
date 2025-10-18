pageextension 50115 "SDG Payroll Manager RC Ext" extends "SDGPayroll Manager Role Center"
{
    layout
    {

    }

    actions
    {
        addafter(PayrollGroup)
        {
            group("Payroll Batch Processing")
            {
                action("Open Payroll Batch Processing")
                {
                    ApplicationArea = All;
                    RunObject = Page "SDGPayroll Batch Process List";
                    Caption = 'Open Payroll Batch Processing';
                    RunPageLink = "Approval Status" = const(Open);
                }
                action("Pending Payroll Batch Processing")
                {
                    ApplicationArea = All;
                    RunObject = Page "SDGPayroll Batch Process List";
                    Caption = 'Pending Payroll Batch Processing';
                    RunPageLink = "Approval Status" = const("Pending Approval");
                }
                action("Released Payroll Batch Processing")
                {
                    ApplicationArea = All;
                    RunObject = Page "SDGPayroll Batch Process List";
                    Caption = 'Released Payroll Batch Processing';
                    RunPageLink = "Approval Status" = const(Approved);
                }
            }
        }
        addafter(NSSF)
        {
            action("SDG Housing Levy")
            {
                ApplicationArea = Basic, Suite;
                Image = Report;
                RunObject = report "SDG Housing Levy";
            }
        }
    }
}