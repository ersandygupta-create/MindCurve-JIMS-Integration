page 50059 "E3 IL Entries Editable"
{

    ApplicationArea = All;
    Caption = 'IL Entries Editable';
    PageType = List;
    Permissions = TableData "Item Ledger Entry" = rmd;
    DeleteAllowed = false;
    InsertAllowed = false;
    ModifyAllowed = true;
    SourceTable = "Item Ledger Entry";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    editable = false;
                    ToolTip = 'Specifies the entry''s Document No.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    editable = false;
                    ToolTip = 'Specifies the entry''s Item No.';
                }
                field("Lot No."; Rec."Lot No.")
                {
                    ApplicationArea = All;
                    editable = false;
                    ToolTip = 'Specifies the entry''s Lot No.';
                }
                field("Expiration Date"; Rec."Expiration Date")
                {
                    ApplicationArea = All;
                    editable = true;
                    ToolTip = 'Specifies the entry''s Expiration Date.';
                }
            }
        }
    }
    // trigger OnOpenPage()
    // var
    //     GLS: Record "General Ledger Setup";
    // begin
    //     if not GLS.Get(UserId) then
    //         Error('GLS not found for user %1.', UserId);

    //     if not GLS."GL Entries Edit" then
    //         Error('You are not authorized GLS to access GL Entries Editable.');
    // end;


}
