pageextension 50061 "E3 HIS Purchase Invoice Card" extends "Purchase Invoice"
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
        modify("Vendor Invoice No.")
        {
            Editable = CanEditInvoiceDetails;
        }
        modify("Document Date")
        {
            Editable = CanEditInvoiceDetails;
        }
        addlast(General)
        {
            field("Store Name"; Rec."Store Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Store Name field';
            }

            field("Purchase Narration"; Rec."Purchase Narration")
            {
                ApplicationArea = All;
                ToolTip = 'Enter purchase narration here.';
                trigger OnValidate()
                begin
                    UpdatePurchCommentLines(Rec);
                end;
            }
        }
        addbefore("No.")
        {
            field("Voucher Type"; Rec."Voucher Type")
            {
                ApplicationArea = All;
                Caption = 'Voucher Type';
                ToolTip = 'Specifies a value Voucher Type';
            }
        }
        addbefore("Posting Date")
        {
            field("GRN Date"; Rec."GRN Date")
            {
                ApplicationArea = All;
                Caption = 'GRN Date';
                ToolTip = 'Specifies a value GRN Date';
            }
        }
        addbefore("Invoice Details")
        {
            group("JIMS Attributes")
            {
                field("DueDate"; Rec."JIMS Due Date")
                {
                    Caption = 'JIMS Due Date';
                    ApplicationArea = All;
                    Editable = Rec."Submit to Finance";
                    ToolTip = 'Specifies when the invoice is due. The program calculates the date using the Payment Terms Code and Document Date fields.';
                }
                field(EditableVendorInvoiceNo; Rec."Vendor Invoice No.")
                {
                    ApplicationArea = All;
                    Caption = 'Vendor Invoice No.';
                    Editable = CanEditInvoiceDetails and not Rec."Self-Billing Invoice";
                    ToolTip = 'Specifies the invoice number provided by the vendor.';
                }
                field(EditableDocumentDate; Rec."Document Date")
                {
                    ApplicationArea = All;
                    Caption = 'Document Date';
                    Editable = CanEditInvoiceDetails;
                    ToolTip = 'Specifies the document date of the vendor invoice.';
                }
            }
        }
        modify(General)
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify("Buy-from")
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify(Control93)
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify("Invoice Details")
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify("Shipping and Payment")
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify("Foreign Trade")
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify(Application)
        {
            Editable = CanEditBillHandlingHeader;
        }
        modify("Tax Information")
        {
            Editable = CanEditBillHandlingHeader;
        }
    }
    actions
    {
        modify(Post)
        {
            trigger OnBeforeAction()
            begin
                ValidatePostingDate();
            end;
        }
        modify(PostAndPrint)
        {
            trigger OnBeforeAction()
            begin
                ValidatePostingDate();
            end;
        }
        modify(PurchaseStatistics)
        {
            trigger OnBeforeAction()
            begin
                ValidatePostingDate();
            end;
        }
        addbefore(Post)
        {
            action(CheckAdvance)
            {
                ApplicationArea = All;
                ToolTip = 'To Check advance settlement';
                Image = Action;
                Caption = 'Check Advance for Vendor';
                Promoted = true;

                trigger OnAction()

                begin
                    CheckAdvance(Rec);
                end;
            }
            action(PrintProformaPurchaseInvoice)
            {
                ApplicationArea = All;
                Caption = 'Print Pro Forma Invoice';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Print the Pro Forma Purchase Invoice.';

                trigger OnAction()
                var
                    PurchHeader: Record "Purchase Header";
                begin
                    CurrPage.SetSelectionFilter(PurchHeader);

                    if PurchHeader.IsEmpty() then
                        Error('Please select a purchase document.');

                    Report.RunModal(
                        Report::"E3 Pro Forma Purchase Invoice",
                        true,
                        false,
                        PurchHeader);
                end;
            }
        }
    }
    local procedure ValidatePostingDate()
    begin
        if Rec."Document Type" <> Rec."Document Type"::Invoice then
            exit;

        if Rec."Posting Date" = WorkDate() then
            exit;
        if Rec."Bill Handling Invoice Created" then
            Rec."Posting Date" := WorkDate();
        CurrPage.SaveRecord();
    end;


    local procedure CheckAdvance(PurchaseHeader: Record "Purchase Header")
    var
        PurchPaybleSetup: Record "Purchases & Payables Setup";
        AdvanceSettlementtSetup: Record E3AdvanceSetllementSetup;
        VendLedgerEntry: Record "Vendor Ledger Entry";
        vendor: Record Vendor;
        remAmount: Decimal;
    begin
        PurchPaybleSetup.Get();
        if PurchPaybleSetup."Enable Advance Settlement" then begin
            vendor.get(Rec."Buy-from Vendor No.");
            AdvanceSettlementtSetup.Reset();
            AdvanceSettlementtSetup.SetRange(VendorPostingGroup, vendor."Vendor Posting Group");
            AdvanceSettlementtSetup.SetRange(Enable, true);
            if AdvanceSettlementtSetup.Find('-') then begin
                VendLedgerEntry.Reset();
                VendLedgerEntry.SetRange("Vendor No.", vendor."No.");
                VendLedgerEntry.SetFilter("Document Type", '%1|%2', "Gen. Journal Document Type"::Payment, "Gen. Journal Document Type"::"Credit Memo");
                if VendLedgerEntry.FindSet() then
                    repeat
                        VendLedgerEntry.CalcFields("Remaining Amount");
                        remAmount += VendLedgerEntry."Remaining Amount";
                    until VendLedgerEntry.Next() = 0;
                if remAmount <> 0 then
                    //Message('Hi');
                Message('Remaining vendor advance of %1 LCY is available', remAmount);
            end;
        end;
    end;


    local procedure UpdatePurchCommentLines(PurchaseHeader: Record "Purchase Header")
    var
        PurchCommentLine: Record "Purch. Comment Line";
        FullText: Text[160];
        FirstPart: Text[80];
        SecondPart: Text[80];
    begin
        FullText := PurchaseHeader."Purchase Narration";

        FirstPart := CopyStr(FullText, 1, 80);
        SecondPart := CopyStr(FullText, 81, 160);

        // Line 1
        if PurchCommentLine.Get(PurchaseHeader."Document Type"::Invoice, PurchaseHeader."No.", 0, 10000) then begin
            PurchCommentLine.Comment := FirstPart;
            PurchCommentLine.Modify();
        end else begin
            PurchCommentLine.Init();
            PurchCommentLine."Document Type" := PurchaseHeader."Document Type"::Invoice;
            PurchCommentLine."No." := PurchaseHeader."No.";
            PurchCommentLine."Document Line No." := 0;
            PurchCommentLine."Line No." := 10000;
            PurchCommentLine.Comment := FirstPart;
            PurchCommentLine.Insert();
        end;

        // Line 2
        if SecondPart <> '' then begin
            if PurchCommentLine.Get(PurchaseHeader."Document Type"::Invoice, PurchaseHeader."No.", 0, 20000) then begin
                PurchCommentLine.Comment := SecondPart;
                PurchCommentLine.Modify();
            end else begin
                PurchCommentLine.Init();
                PurchCommentLine."Document Type" := PurchaseHeader."Document Type"::Invoice;
                PurchCommentLine."No." := PurchaseHeader."No.";
                PurchCommentLine."Document Line No." := 0;
                PurchCommentLine."Line No." := 20000;
                PurchCommentLine.Comment := SecondPart;
                PurchCommentLine.Insert();
            end;
        end else begin
            if PurchCommentLine.Get(PurchaseHeader."Document Type"::Invoice, PurchaseHeader."No.", 0, 20000) then
                PurchCommentLine.Delete();
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        CanEditBillHandlingHeader := not Rec."Bill Handling Invoice Created";
        CanEditInvoiceDetails := not Rec."Submit to Finance";

    end;

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId()) then
            CanEditPurchaseVendor := UserSetup."Purchase VendorCode Name Edit";
    end;

    var
        CanEditPurchaseVendor: Boolean;
        CanEditBillHandlingHeader: Boolean;
        CanEditInvoiceDetails: Boolean;


}