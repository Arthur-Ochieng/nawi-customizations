page 50100 "SDGRejection Comments"
{
    PageType = StandardDialog;

    layout
    {
        area(content)
        {
            group(Control2)
            {
                ShowCaption = false;
                field(RejectComment; RejectComment)
                {
                    ApplicationArea = All;
                    Caption = 'Comment';
                    MultiLine = true;
                }
            }
        }
    }

    actions
    {
    }

    var
        RejectComment: Text;

    procedure GetRejectComment(): Text
    begin
        exit(RejectComment);
    end;

    procedure SetRejectComment(Comment: Text)
    begin
        RejectComment := Comment;
    end;
}

