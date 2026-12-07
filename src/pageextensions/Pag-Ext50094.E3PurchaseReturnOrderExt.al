pageextension 50094 "E3 Purchase Return Order Ext" extends "Purchase Return Order"
{
    layout
    {
        modify("Buy-from Vendor No.")
        {
            Editable = CanEditPurchaseVendor or (Rec."Buy-from Vendor No." = '');
        }
        modify("Buy-from Vendor Name")
        {
            Editable = CanEditPurchaseVendor or (Rec."Buy-from Vendor Name" = '');
        }

        addbefore("No.")
        {
            field("Voucher Type"; Rec."Voucher Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies a value Voucher Type';
            }
        }
        addlast(General)
        {
            field("Item Make Code"; Rec."Item Make Code")
            {
                ApplicationArea = All;
                Caption = 'Item Make Code';
                ToolTip = 'Specifies the unique code of the item make.';
                ShowMandatory = true;
            }
            field("Reason Code"; Rec."Reason Code")
            {
                ApplicationArea = All;
                ShowMandatory = true;
                ToolTip = 'Specifies a value Reason Code field.';
            }
            field("Posting Description"; Rec."Posting Description")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId()) then
            CanEditPurchaseVendor := UserSetup."Purchase VendorCode Name Edit";
    end;

    var
        CanEditPurchaseVendor: Boolean;

}