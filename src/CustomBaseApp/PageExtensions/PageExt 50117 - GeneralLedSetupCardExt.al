pageextension 50117 "SDG General Ledger Setup" extends "General Ledger Setup"
{
    layout
    {
        addlast(General)
        {
            field("SDGDefault Budget Name"; Rec."SDGDefault Budget Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the default budget name to be used in job budgeting.';
            }
        }
    }
}