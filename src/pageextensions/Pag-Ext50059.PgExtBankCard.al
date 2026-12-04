pageextension 50059 "PgExt_Bank Card" extends "Bank Account List"
{

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
        ResponsibilityCenter: Record "Responsibility Center";
    begin
        if not UserSetup.Get(UserId()) then
            exit;

        if UserSetup."Purchase Resp. Ctr. Filter" = '' then
            exit;

        if not ResponsibilityCenter.Get(UserSetup."Purchase Resp. Ctr. Filter") then
            exit;

        if ResponsibilityCenter."Global Dimension 1 Code" <> '' then
            Rec.SetRange(
                "Global Dimension 1 Filter",
                ResponsibilityCenter."Global Dimension 1 Code");
    end;

}
