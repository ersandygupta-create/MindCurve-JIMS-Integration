tableextension 50005 "E3 HIS Purchase Header" extends "Purchase Header"
{
    fields
    {
        modify("Document Date")
        {
            trigger OnAfterValidate()
            begin
                ValidateDocumentDate();
            end;
        }
        modify("Vendor Invoice No.")
        {
            trigger OnBeforeValidate()
            var
                purchrcptHeader: Record "E3 GRN Work Sheet Header";
            begin
                if ("Vendor Invoice No." <> '') and ("Document Type" = "Document Type"::Order) then begin
                    purchrcptHeader.Reset();
                    purchrcptHeader.SetRange("Supplier Code", "Buy-from Vendor No.");
                    purchrcptHeader.SetRange("Purchase Challan No.", "Vendor Invoice No.");
                    purchrcptHeader.SetFilter(IsSent, '%1', true);
                    if purchrcptHeader.FindFirst() then
                        error('Vendor Invoice No. %1 already used', "Vendor Invoice No.");
                end;
            end;

            trigger OnAfterValidate()
            var
                PurchLine: Record "Purchase Line";
            begin
                PurchLine.Reset();
                PurchLine.SetRange("Document Type", Rec."Document Type");
                PurchLine.SetRange("Document No.", Rec."No.");

                if PurchLine.FindSet(true) then
                    repeat
                        PurchLine.Validate("Challan No.", Rec."Vendor Invoice No.");
                        PurchLine.Modify(true);
                    until PurchLine.Next() = 0;
            end;
        }
        modify("Order Date")
        {
            trigger OnAfterValidate()
            begin
                ValidateDocumentDate();
            end;
        }
        modify("Posting Date")
        {
            trigger OnAfterValidate()
            begin
                ValidateDocumentDate();
            end;
        }
        modify("Buy-from Vendor No.")
        {
            trigger onaftervalidate()
            var
                VoucherType: Record "E3 Voucher Type";
            begin
                if "Voucher Type" = '' then
                    exit;
                VoucherType.Get("Voucher Type");
                Validate("Responsibility Center", VoucherType."Responsibility Center");
            end;
        }
        field(50000; "E3 Capex Type"; Enum "E3 Capex Type")
        {
            Caption = 'Capex Type';
            DataClassification = CustomerContent;
        }
        field(50001; "E3 Work Order Type"; Enum "E3 Work Order Type")
        {
            Caption = 'Work Order Type';
            DataClassification = CustomerContent;
        }

        field(50002; "E3 Item Type"; Enum "E3 HIS Item Type")
        {
            Caption = 'Item Type';
            DataClassification = CustomerContent;
        }
        field(50004; "E3 Delivery Terms"; Text[150])
        {
            Caption = 'Delivery Terms';
            DataClassification = CustomerContent;
        }
        field(50005; "Store Name"; Text[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Store Name';
        }
        field(50006; "Advance PO"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Advance PO';

            TableRelation = "Vendor Adv. Pay. Ag. PO" where("Vendor Code" = field("Buy-from Vendor No."));
            trigger OnLookup()
            var
                AdvancedPO: Record "Vendor Adv. Pay. Ag. PO";
                VoucherType: Record "E3 Voucher Type";
                NoSeries: Codeunit "No. Series";
            begin
                // Check if Advance PO already exists for this Purchase Order
                AdvancedPO.Reset();
                AdvancedPO.SetRange("Purchase Order No.", Rec."No.");
                AdvancedPO.SetRange("Entry Type", AdvancedPO."Entry Type"::"Purchase Order");

                if not AdvancedPO.FindFirst() then begin
                    // Create new record only if it does not exist
                    AdvancedPO.Init();
                    AdvancedPO."Entry Type" := AdvancedPO."Entry Type"::"Purchase Order";
                    AdvancedPO."Purchase Order No." := Rec."No.";
                    AdvancedPO."Vendor Code" := Rec."Buy-from Vendor No.";
                    AdvancedPO."Vendor Name" := Rec."Buy-from Vendor Name";
                    AdvancedPO."PO Date" := Rec."Order Date";
                    VoucherType.Reset();
                    VoucherType.SetRange(Code, Rec."Voucher Type");
                    if VoucherType.FindFirst() then
                        if AdvancedPO."Document No" = '' then
                            AdvancedPO."Document No" := NoSeries.GetNextNo(VoucherType."Advance Document Nos.", WorkDate(), true);
                    AdvancedPO.Insert(true);
                end;

                // Update Purchase Order Advance PO field
                if AdvancedPO."Purchase Order No." <> '' then begin
                    Rec.Validate("Advance PO", AdvancedPO."Purchase Order No.");
                    Rec.Modify(true);
                end;

                // Open existing/new record
                Page.Run(Page::"Vendor Advance Pay. Against PO", AdvancedPO);
            end;

        }
        field(50007; "Purchase Narration"; Text[160])
        {
            Caption = 'Purchase Narration';
            DataClassification = CustomerContent;
        }
        field(50008; "W/S DL No."; Text[60])
        {
            Caption = 'W/S DL No.';
            DataClassification = CustomerContent;
        }
        field(50009; "Retail DL No."; Text[60])
        {
            Caption = 'Retail DL No.';
            DataClassification = CustomerContent;
        }
        field(50010; "E3 Indent No."; Code[20])
        {
            Caption = 'Indent No.';
            DataClassification = CustomerContent;
        }
        field(50011; "Exp. CN Value"; Decimal)
        {
            Caption = 'Exp. CN Value';
            DataClassification = CustomerContent;
        }
        field(50012; "Integration PO"; Boolean)
        {
            Caption = 'Integration PO';
            DataClassification = CustomerContent;
        }
        field(50013; "Original Printed"; Boolean)
        {
            Caption = 'Original Printed';
            DataClassification = CustomerContent;
        }
        field(50014; "E3 Send E-Mail"; Boolean)
        {
            Caption = 'E3 Send E-Mail';
            DataClassification = CustomerContent;
        }
        field(50015; "Item Make Code"; Code[20])
        {
            Caption = 'Item Make Code';
            DataClassification = CustomerContent;
            TableRelation = "E3 Item Make Master".Code where("Make Type" = filter('Medicine/Marketing'));
            trigger OnValidate()
            var
                ItemMakeMaster: Record "E3 Item Make Master";
            begin
                if "Item Make Code" = '' then begin
                    "Make Name" := '';
                    exit;
                end;

                ItemMakeMaster.Reset();
                ItemMakeMaster.SetRange(Code, "Item Make Code");
                ItemMakeMaster.SetRange("Make Type", ItemMakeMaster."Make Type"::"Medicine/Marketing");

                if ItemMakeMaster.FindFirst() then
                    "Make Name" := ItemMakeMaster."Company Name"
                else
                    "Make Name" := '';
            end;

        }
        field(50016; "Voucher Type"; Code[20])
        {
            Caption = 'Voucher Type';
            DataClassification = CustomerContent;
            TableRelation = "E3 Voucher Type".Code where("Entry Type" = const(Order));
            trigger OnValidate()
            var
                VoucherType: Record "E3 Voucher Type";
                NoSeries: Codeunit "No. Series";
            begin
                if "Voucher Type" = '' then
                    exit;

                VoucherType.Get("Voucher Type");

                "GRN Voucher Type Name" := VoucherType."GRN Voucher Type Name";
                "Print Caption" := VoucherType."Print Caption";
                Sync := VoucherType.Sync;
                "Item Type" := VoucherType."Item Type";
                "Capex Order" := VoucherType."Capex Order";

                case "Document Type" of
                    "Document Type"::Order:
                        begin
                            VoucherType.TestField("Order Nos.");
                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Order Nos.", WorkDate(), true);
                        end;

                    "Document Type"::Invoice:
                        begin
                            VoucherType.TestField("Purchase Invoice Nos.");

                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Purchase Invoice Nos.", WorkDate(), true);
                        end;

                    "Document Type"::"Return Order":
                        begin
                            VoucherType.TestField("Purchase Return Order Nos.");

                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Purchase Return Order Nos.", WorkDate(), true);
                        end;
                    "Document Type"::"Credit Memo":
                        begin
                            VoucherType.TestField("Purchase Credit Nos.");

                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Purchase Credit Nos.", WorkDate(), true);
                        end;
                end;

                CreateDefaultTerms();
            end;
        }
        field(50017; "GRN Voucher Type Name"; Text[60])
        {
            Caption = 'GRN Voucher Type Name';
            DataClassification = CustomerContent;
        }
        field(50018; "Print Caption"; Text[50])
        {
            Caption = 'Print Caption';
            DataClassification = CustomerContent;
        }
        field(50019; "Price Check"; Boolean)
        {
            Caption = 'Price Check';
            DataClassification = CustomerContent;
        }
        field(50020; Sync; Boolean)
        {
            Caption = 'Sync';
            DataClassification = CustomerContent;
        }
        field(50021; "Advance PO Count"; Integer)
        {
            Caption = 'Advance PO Count';
            FieldClass = FlowField;
            CalcFormula = count("Vendor Adv. Pay. Ag. PO" where("Purchase Order No." = field("No.")));
        }
        field(50022; "Stock Order"; Boolean)
        {
            Caption = 'Stock Order';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50023; "Item Type"; Code[20])
        {
            Caption = 'Item Type';
            DataClassification = CustomerContent;
            TableRelation = "E3 Item Type".Code;
        }
        field(50024; "Make Name"; Text[60])
        {
            Caption = 'Make Name';
            DataClassification = CustomerContent;
        }
        field(50025; "Net Amount"; Decimal)
        {
            Caption = 'Net Amount';
            DataClassification = CustomerContent;
        }
        field(80001; "Receipt No."; code[20])
        {
            Caption = 'Receipt NO.';
            DataClassification = ToBeClassified;
            editable = false;
        }
        field(80002; "Receipt Date"; Date)
        {
            Caption = 'Receipt Date';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(81101; "Submit to Finance"; Boolean)
        {
            Editable = false;
            Caption = 'Submit to Finance';
            DataClassification = CustomerContent;
        }
        field(81102; "Receive Finance"; Boolean)
        {
            Editable = false;
            Caption = 'Receive';
            DataClassification = CustomerContent;
        }
        field(81103; "Submit Doc No."; code[20])
        {
            Editable = false;
            Caption = 'Submit Doc. No.';
            DataClassification = CustomerContent;
        }
        field(81104; "Short Close Reason"; Code[10])
        {
            Caption = 'Short Close Reason Code';
            DataClassification = CustomerContent;
            TableRelation = "Reason Code".Code;
        }
        field(81105; "Short Closed"; Boolean)
        {
            Caption = 'Short Closeed';
            DataClassification = CustomerContent;
            InitValue = false;
        }
        field(81106; "Cancelled"; boolean)
        {
            Caption = 'Cancelled';
            DataClassification = CustomerContent;
            InitValue = false;
        }
        field(81107; "Bill Handling Invoice Created"; Boolean)
        {
            Caption = 'Bill Handling Invoice Created';
            DataClassification = CustomerContent;
        }
        field(81108; "GRN Date"; Date)
        {
            Caption = 'GRN Date';
            DataClassification = CustomerContent;
        }
        field(81109; "JIMS Due Date"; Date)
        {
            Caption = 'JIMS Due Date';
            DataClassification = CustomerContent;
        }
        field(81110; "Capex Order"; boolean)
        {
            Caption = 'Capex Order';
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                PurchaseLine: Record "Purchase Line";
            begin
                if ("Document Type" <> "Document Type"::Order) or not "Capex Order" then
                    exit;

                PurchaseLine.SetRange("Document Type", "Document Type");
                PurchaseLine.SetRange("Document No.", "No.");
                PurchaseLine.SetFilter(Type, '<>%1', PurchaseLine.Type::Item);
                if PurchaseLine.FindFirst() then
                    PurchaseLine.TestField(Type, PurchaseLine.Type::Item);
            end;
        }

    }


    procedure CreateDefaultTerms()
    var
        TermsSetup: Record "E3 Order Terms & Conditions";
        CommentLine: Record "Purch. Comment Line";
        LineNo: Integer;
    begin
        if "Voucher Type" = '' then
            exit;

        CommentLine.Reset();
        CommentLine.SetRange("Document Type", "Document Type");
        CommentLine.SetRange("No.", "No.");

        if not CommentLine.IsEmpty() then
            CommentLine.DeleteAll();

        CommentLine.Reset();
        CommentLine.SetRange("Document Type", "Document Type");
        CommentLine.SetRange("No.", "No.");

        if CommentLine.FindLast() then
            LineNo := CommentLine."Line No." + 10000
        else
            LineNo := 10000;

        TermsSetup.Reset();
        TermsSetup.SetRange("Voucher Type", "Voucher Type");
        TermsSetup.SetRange(Active, true);

        if TermsSetup.FindSet() then
            repeat
                CommentLine.Init();
                CommentLine."Document Type" := "Document Type";
                CommentLine."No." := "No.";
                CommentLine."Line No." := LineNo;
                CommentLine.Date := WorkDate();

                CommentLine."Order Terms" := TermsSetup.Description;
                CommentLine.Comment := TermsSetup."Default Value";

                CommentLine.Insert();

                LineNo += 10000;
            until TermsSetup.Next() = 0;
    end;

    trigger OnBeforeInsert()
    begin
        if "Document Type" = "Document Type"::Order then
            Rec.TestField("Voucher Type");
    end;

    trigger OnBeforeDelete()
    var
        UserSetup: Record "User Setup";
    begin
        case Rec."Document Type" of
            Rec."Document Type"::Invoice:
                begin
                    if (Rec."Submit Doc No." <> '') and Rec."Submit to Finance" then
                        Error(
                            'Purchase invoice %1 is submitted to Finance and cannot be deleted.',
                            Rec."No.");
                end;

            Rec."Document Type"::Order:
                begin
                    if not UserSetup.Get(UserId) then
                        Error('User Setup is not defined for user %1.', UserId);

                    if not UserSetup."PO Delete" then
                        Error(
                            'You do not have permission to delete Purchase Order %1.',
                            Rec."No.");

                    CheckIndentPO(Rec);
                    CheckPurchLine(Rec);
                end;
        end;
    end;

    local procedure ValidateDocumentDate()
    begin
        if ("Order Date" <> 0D) and
           ("Document Date" < "Order Date")
        then
            Error(
                'Document Date %1 must be greater than or equal to Order Date %2.',
                "Document Date",
                "Order Date");

        if ("Posting Date" <> 0D) and
           ("Document Date" > "Posting Date")
        then
            Error(
                'Document Date %1 must be less than or equal to Posting Date %2.',
                "Document Date",
                "Posting Date");
    end;

    local procedure CheckIndentPO(Purchaseeader: Record "Purchase Header")
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.Reset();
        purchline.SetRange("Document Type", Purchaseeader."Document Type");
        PurchLine.SetRange("Document No.", Purchaseeader."No.");
        PurchLine.SetFilter("Indent Line Remarks", '<>%1', '');
        if PurchLine.Find('-') then
            Error('Indent PO Can not be deleted.');
    end;

    local procedure CheckPurchLine(Var PurchHeader: Record "Purchase Header")
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.Reset();
        purchline.SetRange("Document Type", PurchHeader."Document Type");
        PurchLine.SetRange("Document No.", PurchHeader."No.");
        PurchLine.SetFilter("Purch Rcpt No.", '<>%1', '');
        PurchLine.SetFilter("Purch Rcpt Line No.", '<>%1', 0);
        if PurchLine.Find('-') then
            Error('Purchase Invoice Created by Rcpt line can not be deleted.');
    end;

    procedure CalculateGSTAmount()
    var
        PurchLine: Record "Purchase Line";
        TaxTransactionValue: Record "Tax Transaction Value";
        GSTSetup: Record "GST Setup";
        GSTAmount: Decimal;
        TotalAmt: Decimal;
        HasGSTSetup: Boolean;
    begin
        HasGSTSetup := GSTSetup.Get();

        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."No.");
        if PurchLine.FindSet() then
            repeat
                // Amount includes both line and invoice discounts.
                TotalAmt += PurchLine.Amount;

                if HasGSTSetup and (GSTSetup."GST Tax Type" <> '') then begin
                    TaxTransactionValue.Reset();
                    TaxTransactionValue.SetRange("Tax Record ID", PurchLine.RecordId);
                    TaxTransactionValue.SetRange("Tax Type", GSTSetup."GST Tax Type");
                    TaxTransactionValue.SetRange("Value Type", TaxTransactionValue."Value Type"::COMPONENT);
                    // Match the GST components used by the purchase order report.
                    // Other components can contain the taxable base amount.
                    TaxTransactionValue.SetFilter("Value ID", '%1|%2|%3', 2, 3, 6);
                    TaxTransactionValue.SetFilter(Percent, '<>%1', 0);
                    if TaxTransactionValue.FindSet() then
                        repeat
                            GSTAmount += TaxTransactionValue.Amount;
                        until TaxTransactionValue.Next() = 0;
                end;
            until PurchLine.Next() = 0;

        if "Net Amount" <> TotalAmt + GSTAmount then begin
            "Net Amount" := TotalAmt + GSTAmount;
            Modify(false);
        end;
    end;

    procedure UpdateItemMakeName()
    var
        ItemMakeMaster: Record "E3 Item Make Master";
    begin
        if "Item Make Code" = '' then begin
            "Make Name" := '';
            exit;
        end;

        ItemMakeMaster.Reset();
        ItemMakeMaster.SetRange(Code, "Item Make Code");
        ItemMakeMaster.SetRange("Make Type", ItemMakeMaster."Make Type"::"Medicine/Marketing");

        if ItemMakeMaster.FindFirst() then
            "Make Name" := ItemMakeMaster."Company Name"
        else
            "Make Name" := '';
    end;

    trigger OnAfterInsert()
    var
        VoucherType: Record "E3 Voucher Type";
    begin
        // If ("GRN Voucher Type Name") = '' then begin
        //     VoucherType.Reset();
        //     VoucherType.SetRange("GRN Voucher Type Code", rec."Voucher Type");
        //     if VoucherType.Find('-') then
        //         "GRN Voucher Type Name" := VoucherType."GRN Voucher Type Name"
        //     else
        //         Error('Voucher Type Name can n''t be blank');
        // end;
    end;
}