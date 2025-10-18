report 50100 "SDG Housing Levy"
{
    UsageCategory = ReportsAndAnalysis;
    DefaultRenderingLayout = "Housing Levy";
    ApplicationArea = All;

    dataset
    {
        dataitem(Emp; Employee)
        {
            PrintOnlyIfDetail = true;
            column(TAXNumber; SDGTAXNumber) { }
            column(JobTitle; "Job Title") { }
            column(NHIFNumber; "SDGNHIF Number") { }
            column(NSSFNumber; "SDGNSSF Number") { }
            column(BirthDate; "Birth Date") { }
            column(IDPassportNo; "SDGID / Passport Number") { }
            dataitem("Payroll Master"; "SDGPayroll Master")
            {
                DataItemLinkReference = Emp;
                DataItemLink = "Payroll No" = field("No.");
                RequestFilterFields = "Year Code", "Month Code", "Payroll No";
                column(Payroll_ID; "Payroll ID") { }
                column(Payroll_No; "Payroll No") { }
                column(Year_Code; "Year Code") { }
                column(Month; Month) { }
                column(Month_Code; "Month Code") { }
                column(Employee_Name; "Employee Name") { }
                column(HousingLevyEmployee; "Housing Levy Employee") { }
                column(HousingLevyEmployer; "Housing Levy Employer") { }
                dataitem("Company Information"; "Company Information")
                {
                    column(Name; Name) { }
                }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName) { }
            }
        }
        trigger OnOpenPage()
        begin
            InputDate := Today;
            Day := Date2DMY(InputDate, 1);
            Month := Format(Date2DMY(InputDate, 2));
            Year := Format(Date2DMY(InputDate, 3));

            "Payroll Master".SetFilter("Year Code", Year);
            "Payroll Master".SetFilter("Month Code", Month);
        end;
    }

    rendering
    {
        layout("Housing Levy")
        {
            Type = RDLC;
            LayoutFile = './src/Reports/Report 50100 - HousingLevy.rdl';
        }
    }

    var
        InputDate: Date;
        Day: Integer;
        Month: Code[20];
        Year: Code[20];
}