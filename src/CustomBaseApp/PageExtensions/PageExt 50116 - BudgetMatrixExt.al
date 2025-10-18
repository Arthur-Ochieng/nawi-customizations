pageextension 50116 "SDGBudget Ext" extends Budget
{
    layout
    {
    }

    actions
    {
        addlast(processing)
        {
            action("Update Budget with Job Lines")
            {
                ApplicationArea = All;
                Image = UpdateXML;
                Promoted = true;
                trigger OnAction()
                begin
                    BudgetInsert.Run();
                end;
            }
        }
    }

    var
        BudgetInsert: Report "Insert Job Lines to Budget";
}