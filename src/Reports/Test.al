// report XXXX "NSSF Report"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     Caption = 'NSSF Report';
//     RDLCLayout = 'ReportLayouts/NSSFReport.rdl';
//     // WordLayout='ReportLayouts/MyReportWord.docx';
//     // DefaultLayout=Word;
//     dataset
//     {
//         dataitem(Employee; Employee)
//         {
//             PrintOnlyIfDetail = true;
//             // DataItemLinkReference = Benefits;
//             // DataItemLink = "No." = field("Payroll No");


//             column(TAXNumber; SDGTAXNumber) { }
//             column(Job_Title; "Job Title") { }
//             column(NHIF_Number; "SDGNHIF Number") { }
//             column(NSSF_Number; "SDGNSSF Number") { }
//             column(Birth_Date; "Birth Date") { }

//             column(ID___Passport_Number; "SDGID / Passport Number") { }

//             dataitem("Payroll Master"; "SDGPayroll Master")
//             {
//                 DataItemLinkReference = Employee;
//                 DataItemLink = "Payroll No" = field("No.");

//                 RequestFilterFields = "Year Code", "Month Code", "Payroll No";
//                 column(Payroll_ID; "Payroll ID")
//                 {
//                 }
//                 column(Payroll_No; "Payroll No")
//                 {
//                 }
//                 column(Year_Code; "Year Code") { }
//                 column(Month; Month) { }
//                 column(Month_Code; "Month Code") { }
//                 column(Employee_Name; "Employee Name") { }


//                 column(NSSF_Amount; "NSSF Amount") { }
//                 column(NSSF_Employer_Contr_; "NSSF Employer Contr.") { }

//                 dataitem("Company Information"; "Company Information")
//                 {
//                     column(Name; Name) { }
//                 }
//             }

//         }
//     }
//     requestpage
//     {
//         layout
//         {
//             area(content)
//             {
//                 group("General Filters")
//                 {

//                 }
//             }
//         }
//         actions
//         {
//             area(processing)
//             {

//             }
//         }
//         trigger
//                 OnOpenPage()

//         begin
//             InputDate := Today;
//             Day := Date2DMY(InputDate, 1);
//             Month := Format(Date2DMY(InputDate, 2));
//             Year := Format(Date2DMY(InputDate, 3));

//             "Payroll Master".SetFilter("Year Code", Year);
//             "Payroll Master".SetFilter("Month Code", Month);

//         end;
//     }
//     var
//         HideDetails: Boolean;
//         InputDate: Date;
//         Day: Integer;
//         Month: Code[20];
//         Year: Code[20];
// }