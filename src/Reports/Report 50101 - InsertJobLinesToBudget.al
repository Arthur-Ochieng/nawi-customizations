report 50101 "Insert Job Lines to Budget"
{
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;
    ApplicationArea = All;
    UseRequestPage = false;

    dataset
    {
        dataitem(JobLines; "Job Planning Line")
        {
            RequestFilterFields = "Job No.", "Job Task No.";
            DataItemTableView = SORTING("Job No.", "Job Task No.") WHERE("Line Type" = const(Budget), Type = const("G/L Account"));
            trigger OnAfterGetRecord()
            begin
                // if JobLines."SDGReference No." <> 0 then
                //     CurrReport.Skip();
                // Total months for this line
                TotalMonths := GetMonthsBetween("Planning Date", "Planned Delivery Date");
                if TotalMonths = 0 then
                    exit;

                // Overlapping months with fiscal year
                OverlapMonths := GetMonthsWithinPeriod("Planning Date", "Planned Delivery Date", FiscalStart, FiscalEnd);
                // Prorate cost by overlap
                ProratedCost := Round(JobLines."Total Cost" * OverlapMonths / TotalMonths, 0.01);
                // Insert Record
                BudgetEntry.Init();
                BudgetEntry."Entry No." := GetLastEntryNo();
                BudgetEntry."G/L Account No." := JobLines."No.";
                BudgetEntry.Description := JobLines.Description;
                BudgetEntry."Budget Name" := GenLedSetup."SDGDefault Budget Name";
                BudgetEntry.Description := JobLines.Description;
                // BudgetEntry.Date := JobLines."Planning Due Date";
                BudgetEntry.Date := FiscalEnd;
                if IsDebitAccount(JobLines."No.") then
                    BudgetEntry.Amount := ProratedCost
                else
                    BudgetEntry.Amount := -abs(ProratedCost);
                If JobRec.Get(JobLines."Job No.") then begin
                    Clear(SourceDict);
                    SourceDict.Add(Database::Job, JobRec."No.");
                    SourceList.Add(SourceDict);
                    // Get full Dimension Set ID including all shortcut dimensions
                    DimSetID := DimMgt.GetDefaultDimID(SourceList, '', GlobalDim1, GlobalDim2, 0, 0);

                    // Apply dimensions
                    BudgetEntry."Dimension Set ID" := DimSetID;
                    // BudgetEntry."Global Dimension 1 Code" := GlobalDim1;
                    // BudgetEntry."Global Dimension 2 Code" := GlobalDim2;

                    // If you extend G/L Budget Entry with shortcut dim fields:
                    GetShortcutDims(DimSetID, ShortcutDim3, ShortcutDim4);
                    BudgetEntry."Budget Dimension 3 Code" := ShortcutDim3;
                    BudgetEntry."Budget Dimension 4 Code" := ShortcutDim4;
                    BudgetEntry.Insert();
                    // Update Job Planning Line with reference
                    PlanLines.Reset();
                    if PlanLines.Get(JobLines."Job No.", JobLines."Job Task No.", JobLines."Line No.") then;
                    PlanLines."SDGReference No." := BudgetEntry."Entry No.";
                    PlanLines.Modify();
                end;
            end;

            trigger OnPreDataItem()
            begin
                BudgetEntry.Reset();
                BudgetEntry.DeleteAll();

                if not GenLedSetup.Get() then
                    Error(Error101);
                GenLedSetup.TestField("SDGDefault Budget Name");

                FiscalStart := GetFiscalYearStart(Today);
                FiscalEnd := GetFiscalYearEnd(Today);

                // Only include job lines that overlap this fiscal year
                JobLines.SetFilter("Planning Date", '..%1', FiscalEnd);
                JobLines.SetFilter("Planned Delivery Date", '%1..', FiscalStart);
            end;
        }

    }
    local procedure GetLastEntryNo(): Integer
    begin
        BudgetEntry.Reset();
        if BudgetEntry.FindLast() then
            exit(BudgetEntry."Entry No." + 1)
        else
            exit(1);
    end;

    var
        GenLedSetup: Record "General Ledger Setup";
        PlanLines: Record "Job Planning Line";
        Error101: Label 'Kindly setup the general ledger information before proceeding';
        BudgetEntry: Record "G/L Budget Entry";
        DimMgt: Codeunit DimensionManagement;
        FiscalStart, FiscalEnd : Date;
        ProratedCost: Decimal;
        JobRec: Record Job;
        DimSetID, TotalMonths, OverlapMonths : Integer;
        ShortcutDim3, ShortcutDim4, GlobalDim1, GlobalDim2 : Code[20];
        SourceList: List of [Dictionary of [Integer, Code[20]]];
        SourceDict: Dictionary of [Integer, Code[20]];


    procedure GetShortcutDims(DimSetID: Integer; var ShortcutDim3: Code[20]; var ShortcutDim4: Code[20])
    var
        DimMgt: Codeunit DimensionManagement;
        TempDimSetEntry: Record "Dimension Set Entry" temporary;
        GLSetup: Record "General Ledger Setup";
    begin
        // Initialize
        ShortcutDim3 := '';
        ShortcutDim4 := '';

        // Load the full dimension set
        DimMgt.GetDimensionSet(TempDimSetEntry, DimSetID);

        // Get system-wide shortcut dimension mapping
        GLSetup.Get();

        if TempDimSetEntry.FindSet() then
            repeat
                case TempDimSetEntry."Dimension Code" of
                    GLSetup."Shortcut Dimension 3 Code":
                        ShortcutDim3 := TempDimSetEntry."Dimension Value Code";
                    GLSetup."Shortcut Dimension 4 Code":
                        ShortcutDim4 := TempDimSetEntry."Dimension Value Code";
                end;
            until TempDimSetEntry.Next() = 0;
    end;

    local procedure IsDebitAccount(DocNo: Code[20]): Boolean
    var
        GLAccnt: Record "G/L Account";
    begin
        if GLAccnt.Get(DocNo) then begin
            case GLAccnt."Account Category" of
                GLAccnt."Account Category"::Expense,
                GLAccnt."Account Category"::Assets:
                    exit(true);
            end;
        end;
        exit(false);
    end;

    local procedure GetFiscalYearStart(AnyDate: Date): Date
    var
        Yr: Integer;
    begin
        Yr := Date2DMY(AnyDate, 3);
        if Date2DMY(AnyDate, 2) < 10 then
            exit(DMY2Date(1, 10, Yr - 1))
        else
            exit(DMY2Date(1, 10, Yr));
    end;

    local procedure GetFiscalYearEnd(AnyDate: Date): Date
    var
        FYStart: Date;
    begin
        FYStart := GetFiscalYearStart(AnyDate);
        exit(CalcDate('<1Y>', FYStart) - 1);
    end;

    local procedure GetMonthsBetween(StartDate: Date; EndDate: Date): Integer
    begin
        if EndDate < StartDate then
            exit(0);
        exit((Date2DMY(EndDate, 3) - Date2DMY(StartDate, 3)) * 12 +
             (Date2DMY(EndDate, 2) - Date2DMY(StartDate, 2)) + 1);
    end;


    local procedure GetMonthsWithinPeriod(PlnStart: Date; PlnEnd: Date; FYStart: Date; FYEnd: Date): Integer
    var
        OverlapStart: Date;
        OverlapEnd: Date;
    begin
        if PlnStart > FYStart then
            OverlapStart := PlnStart
        else
            OverlapStart := FYStart;

        if PlnEnd < FYEnd then
            OverlapEnd := PlnEnd
        else
            OverlapEnd := FYEnd;

        if OverlapEnd < OverlapStart then
            exit(0);

        exit(GetMonthsBetween(OverlapStart, OverlapEnd));
    end;


}