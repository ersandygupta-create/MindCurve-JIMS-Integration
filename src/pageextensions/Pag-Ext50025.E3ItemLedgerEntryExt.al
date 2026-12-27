pageextension 50025 "E3 Item Ledger Entries Ext" extends "Item Ledger Entries"
{
    layout
    {
        addlast(Control1)
        {
            field(SystemCreatedAt; Rec.SystemCreatedAt)
            {
                ApplicationArea = All;
                Caption = 'Created DateTime';
                ToolTip = 'Specifies the date and time when the record was created.';
            }
        }
    }

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId());

        if not UserSetup."Item Ledger View" then
            Error('You do not have permission to view Item Ledger Entries.');
    end;
}
