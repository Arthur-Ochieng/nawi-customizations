pageextension 50110 "Approval Entries" extends "Approval Entries"
{
    layout
    {
        addafter(Details)
        {
            // field(Description; Rec.SDGDescription)
            // {
            //     ApplicationArea = All;
            // }
        }
    }
    actions
    {
    }
    views
    {
        addfirst
        {
            view(Status)
            {
                Caption = 'Status Filter';
                Filters = where(status = filter(Open));
            }
        }
    }
    // procedure Setfilters2(TableId: Integer; DocumentType: Enum "Approval Document Type"; DocumentNo: Code[20])
    // begin
    //     if TableId <> 0 then begin
    //         Rec.FilterGroup(2);
    //         Rec.SetCurrentKey("Table ID", "Document Type", "Document No.", "Date-Time Sent for Approval");
    //         Rec.SetRange("Table ID", TableId);
    //         Rec.SetRange("Document Type", DocumentType);
    //         if DocumentNo <> '' then
    //             Rec.SetRange("Document No.", DocumentNo);
    //         Rec.FilterGroup(0);
    //     end;
    // end;

    // procedure BankReconSetfilters2(TableId: Integer; DocumentType: Enum "Approval Document Type"; DocumentNo: Code[20])
    // begin
    //     if TableId <> 0 then begin
    //         Rec.FilterGroup(2);
    //         Rec.SetCurrentKey("Table ID", "Document Type", "Document No.", "Date-Time Sent for Approval");
    //         Rec.SetRange("Table ID", TableId);
    //         Rec.SetRange("Document Type", DocumentType);
    //         if DocumentNo <> '' then
    //             Rec.SetRange("Document No.", DocumentNo);
    //         Rec.FilterGroup(0);
    //     end;
    // end;

    // procedure Setfilters2II(TableId: Integer; DocumentNo: Code[20])
    // begin
    //     if TableId <> 0 then begin
    //         Rec.SetCurrentKey("Table ID", "Document Type", "Document No.", "Date-Time Sent for Approval");
    //         Rec.SetRange("Table ID", TableId);
    //         if DocumentNo <> '' then
    //             Rec.SetRange("Document No.", DocumentNo);
    //     end;
    // end;

    // procedure Setfilters2(TableId: Integer; DocumentNo: Code[20])
    // begin
    //     if TableId <> 0 then begin
    //         Rec.SetCurrentKey("Table ID", "Document Type", "Document No.", "Date-Time Sent for Approval");
    //         Rec.SetRange("Table ID", TableId);
    //         if DocumentNo <> '' then
    //             Rec.SetRange("Document No.", DocumentNo);
    //     end;
    // end;
}
