pageextension 50118 "E3 Posted Purch Rcpt Subform" extends "Posted Purchase Rcpt. Subform"
{
    actions
    {
        modify("&Undo Receipt")
        {
            Visible = CanUndoReceipt;
        }
    }

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId()) then
            CanUndoReceipt := UserSetup."Undo Receipt";
    end;

    var
        CanUndoReceipt: Boolean;
}