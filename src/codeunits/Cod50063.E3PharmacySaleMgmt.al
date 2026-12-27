
codeunit 50063 "E3 Pharmacy Sales Posting"
{
    Permissions =
        tabledata "E3 Pharmacy Sale Header" = rm,
        tabledata "E3 Pharmacy Sale Lines" = r,
        tabledata "E3 Pharmacy Sale Setup" = r,
        tabledata "Sales Header" = rimd,
        tabledata "Sales Line" = rimd,
        tabledata "Sales Invoice Header" = r,
        tabledata "Sales Cr.Memo Header" = r,
        tabledata "Reservation Entry" = rimd;

    trigger OnRun()
    begin
        ProcessPendingSalesInvoices();
    end;

    procedure ProcessPendingSalesInvoices()
    var
        PharmacySaleHeader: Record "E3 Pharmacy Sale Header";
        EarlierPendingSale: Record "E3 Pharmacy Sale Header";
        IntegrationSetup: Record "E3 HIS Integartion Setup";
        ProcessingDate: Date;
        DateStarted: Boolean;
    begin
        // Get Integration Setup.
        if not IntegrationSetup.FindFirst() then
            Error('E3 HIS Integration Setup not found.');

        // Process only when Auto Pharmacy Posting is enabled.
        if not IntegrationSetup."Auto Pharmacy Posting Enabled" then
            exit;

        PharmacySaleHeader.Reset();
        // Process pending invoices oldest first, with entry number breaking date ties.
        PharmacySaleHeader.SetCurrentKey("Is Created", "Bill Date", "Entry No.");
        PharmacySaleHeader.Ascending(true);
        PharmacySaleHeader.SetRange("Is Created", false);

        if PharmacySaleHeader.FindSet() then
            repeat
                if not DateStarted or (ProcessingDate <> PharmacySaleHeader."Bill Date") then begin
                    ProcessingDate := PharmacySaleHeader."Bill Date";
                    DateStarted := true;

                    EarlierPendingSale.SetRange("Is Created", false);
                    EarlierPendingSale.SetFilter("Bill Date", '<%1', ProcessingDate);
                    if not EarlierPendingSale.IsEmpty() then
                        exit;
                end;

                ProcessPharmacySaleDocument(PharmacySaleHeader);
            until PharmacySaleHeader.Next() = 0;
    end;

    local procedure ProcessPharmacySaleDocument(var PharmacySaleHeader: Record "E3 Pharmacy Sale Header"): Text
    var
        CurrentHeader: Record "E3 Pharmacy Sale Header";
        PharmacySaleDocument: Codeunit "E3 Pharmacy Sale Document";
        ErrorDescription: Text;
    begin
        // Finish any pending page changes before opening the document transaction.
        Commit();
        ClearLastError();
        if PharmacySaleDocument.Run(PharmacySaleHeader) then
            exit('');

        // The failed codeunit run rolled back all document changes.
        ErrorDescription := GetLastErrorText();
        CurrentHeader.LockTable();
        if CurrentHeader.Get(PharmacySaleHeader."Entry No.", PharmacySaleHeader."Entry Type",
             PharmacySaleHeader."Document Type", PharmacySaleHeader."Document Number")
        then
            if not CurrentHeader."Is Created" then begin
                CurrentHeader."Error Description" :=
                    CopyStr(ErrorDescription, 1, MaxStrLen(CurrentHeader."Error Description"));
                CurrentHeader.Modify(true);
            end;

        Commit();
        exit(ErrorDescription);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure InitSalesInvoice(EntryType: Option; DocumentType: Text[50]; DocumentNo: Code[20])
    var
        Customer: Record Customer;
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        PharmacySaleHeader: Record "E3 Pharmacy Sale Header";
        PharmacySaleLine: Record "E3 Pharmacy Sale Lines";
        PharmacySaleSetup: Record "E3 Pharmacy Sale Setup";
        IntegrationSetup: Record "E3 HIS Integartion Setup";
        LineNo: Integer;
        InvoiceNo: Code[20];
    begin
        // Re-read the source under a lock to serialize attempts for this document.
        PharmacySaleHeader.LockTable();
        PharmacySaleHeader.Reset();
        PharmacySaleHeader.SetRange("Entry Type", EntryType);
        PharmacySaleHeader.SetRange("Document Type", DocumentType);
        PharmacySaleHeader.SetRange("Document Number", DocumentNo);

        if not PharmacySaleHeader.FindFirst() then
            Error(
                'Pharmacy Sales Header not found. Entry Type: %1, Document Type: %2, Document No.: %3.',
                EntryType,
                DocumentType,
                DocumentNo);

        // Never process completed source documents.
        if PharmacySaleHeader."Is Created" then
            exit;

        PharmacySaleHeader.TestField("Document Number");
        InvoiceNo := PharmacySaleHeader."Document Number";

        // Duplicate posting protection.

        if IsSalesDocumentPosted(EntryType, InvoiceNo) then begin
            UpdatePharmacySaleStatus(
                EntryType,
                DocumentType,
                DocumentNo,
                true,
                '');
            exit;
        end;

        // Do not create another unposted invoice.
        SalesHeader.Reset();
        SalesHeader.SetRange("Document Type", GetSalesDocumentType(EntryType));
        SalesHeader.SetRange("No.", InvoiceNo);

        if SalesHeader.FindFirst() then
            Error(
                'Unposted %1 %2 already exists.',
                GetSalesDocumentCaption(EntryType), InvoiceNo);

        // Find Customer from E3 Pharmacy Sale Setup.
        PharmacySaleSetup.Reset();
        PharmacySaleSetup.SetRange("Entry Type", PharmacySaleHeader."Entry Type");
        PharmacySaleSetup.SetRange("Document Type", PharmacySaleHeader."Document Type");
        PharmacySaleSetup.SetRange("Shortcut Dimension 1 Code", PharmacySaleHeader."Business Unit");
        PharmacySaleSetup.SetRange("Account Type", PharmacySaleSetup."Account Type"::Customer);

        if not PharmacySaleSetup.FindFirst() then
            Error(
                'Pharmacy Sale Setup not found. Entry Type: %1, Document Type: %2, BU Code: %3, Account Type: Customer.',
                PharmacySaleHeader."Entry Type",
                PharmacySaleHeader."Document Type",
                PharmacySaleHeader."Business Unit");

        PharmacySaleSetup.TestField("Account No.");

        // Find Pharmacy Sales Lines.
        PharmacySaleLine.Reset();
        PharmacySaleLine.SetRange("Entry Type", PharmacySaleHeader."Entry Type");
        PharmacySaleLine.SetRange("Document Type", PharmacySaleHeader."Document Type");
        PharmacySaleLine.SetRange("Document Number", PharmacySaleHeader."Document Number");

        if not PharmacySaleLine.FindSet(true) then
            Error('Pharmacy Sales Lines not found for Document No. %1.', InvoiceNo);

        // Validate all source lines before creating invoice.
        repeat
            PharmacySaleLine.TestField("D365 Item Code");
            PharmacySaleLine.TestField("D365 Unit Code");

            if PharmacySaleLine.Quantity = 0 then
                Error(
                    'Quantity must be greater than zero on line %1. Document No. %2.',
                    PharmacySaleLine."Line Number",
                    InvoiceNo);
        until PharmacySaleLine.Next() = 0;

        // Create Sales Invoice Header.
        SalesHeader.Init();
        SalesHeader.Validate("Document Type", GetSalesDocumentType(EntryType));
        SalesHeader."No." := InvoiceNo;
        SalesHeader.Insert(true);
        if SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo" then
            SalesHeader."Posting No." := InvoiceNo;

        // Assign Customer.
        SalesHeader.Validate("Sell-to Customer No.", PharmacySaleSetup."Account No.");

        // Assign Posting Date and Document Date.
        if PharmacySaleHeader."Bill Date" <> 0D then begin
            SalesHeader.Validate("Posting Date", PharmacySaleHeader."Bill Date");
            SalesHeader.Validate("Document Date", PharmacySaleHeader."Bill Date");
        end;

        if PharmacySaleHeader."Location Code" <> '' then
            SalesHeader.Validate(
                "Location Code",
                PharmacySaleHeader."Location Code");

        if PharmacySaleHeader."Business Unit" <> '' then
            SalesHeader.Validate("Shortcut Dimension 1 Code", PharmacySaleHeader."Business Unit");

        if PharmacySaleHeader."Bill No." <> '' then
            SalesHeader.Validate(
                "External Document No.",
                CopyStr(
                    PharmacySaleHeader."Bill No.",
                    1,
                    MaxStrLen(SalesHeader."External Document No.")));
        SalesHeader."Pharmacy Amount" := GetSalesValue(EntryType, PharmacySaleHeader."OH Amt Net");
        SalesHeader."Pharmacy Integration" := true;
        SalesHeader.Validate("Invoice Type", PharmacySaleSetup."Invoice Type");
        Customer.Get(SalesHeader."Sell-to Customer No.");
        if SalesHeader."Payment Method Code" <> Customer."Payment Method Code" then
            SalesHeader.Validate("Payment Method Code", Customer."Payment Method Code");

        SalesHeader.Modify(true);

        if not PharmacySaleLine.FindSet(true) then
            Error('Pharmacy Sales Lines not found for Document No. %1.', InvoiceNo);

        // Create Sales Invoice Lines.
        LineNo := 0;

        repeat
            LineNo += 10000;

            SalesLine.Init();
            SalesLine.Validate("Document Type", SalesHeader."Document Type");
            SalesLine.Validate("Document No.", SalesHeader."No.");

            SalesLine."Line No." := LineNo;
            SalesLine.Insert(true);

            SalesLine.Validate(Type, SalesLine.Type::Item);
            SalesLine.Validate("No.", PharmacySaleLine."D365 Item Code");
            SalesLine.Validate("Unit of Measure Code", PharmacySaleLine."D365 Unit Code");
            SalesLine.Validate(Quantity, Abs(PharmacySaleLine.Quantity));
            if PharmacySaleLine.Quantity = 0 then
                Error(
                    'Quantity cannot be zero on line %1.',
                    PharmacySaleLine."Line Number");

            SalesLine.Validate("Price Inclusive of Tax", PharmacySaleSetup."Price Inclusive of Tax");
            SalesLine.Validate("Unit Price Incl. of Tax", GetSalesValue(EntryType, PharmacySaleLine."OH Amt Gross") / Abs(PharmacySaleLine.Quantity));
            SalesLine.Validate(Exempted, PharmacySaleSetup.Exempted);
            SalesLine.Validate("Unit Price", GetSalesValue(EntryType, PharmacySaleLine."OH Amt Gross") / Abs(PharmacySaleLine.Quantity));

            if PharmacySaleLine."Business Unit" <> '' then
                SalesLine.Validate("Shortcut Dimension 1 Code", PharmacySaleLine."Business Unit");

            if PharmacySaleHeader."Location Code" <> '' then
                SalesLine.Validate("Location Code", PharmacySaleHeader."Location Code");
            if GetSalesValue(EntryType, PharmacySaleLine."OH Amt Discount") < 0 then
                Error(
                    'Discount Amount cannot be negative on Pharmacy Sale Line %1.',
                    PharmacySaleLine."Line Number");

            if PharmacySaleLine."OH Amt Discount" <> 0 then
                SalesLine.Validate("Line Discount Amount", GetSalesValue(EntryType, PharmacySaleLine."OH Amt Discount"));

            SalesLine.Modify(true);

            // Create Item Tracking using existing Pharmacy Batch No.
            if PharmacySaleLine."Batch No." <> '' then
                CreateLotTracking(SalesLine, PharmacySaleLine."Batch No.");

        until PharmacySaleLine.Next() = 0;

        // Check Integration Setup.
        if not IntegrationSetup.FindFirst() then
            Error('E3 HIS Integration Setup not found.');

        // Automatically post only when enabled.
        if IntegrationSetup."Auto Pharmacy Posting Enabled" then begin
            PostSalesInvoice(EntryType, InvoiceNo);

            // Verify posted invoice.

            if not IsSalesDocumentPosted(EntryType, InvoiceNo) then
                Error(
                    '%1 %2 was not posted successfully.', GetSalesDocumentCaption(EntryType),
                    InvoiceNo);
        end;

        // Mark source Pharmacy Sale Header as Created.
        UpdatePharmacySaleStatus(
            EntryType,
            DocumentType,
            DocumentNo,
            true,
            '');
    end;

    local procedure GetSalesDocumentType(EntryType: Option): Enum "Sales Document Type"
    var
        PharmacySaleHeader: Record "E3 Pharmacy Sale Header";
    begin
        if EntryType = PharmacySaleHeader."Entry Type"::"Credit Memo" then
            exit(Enum::"Sales Document Type"::"Credit Memo");

        exit(Enum::"Sales Document Type"::Invoice);
    end;

    local procedure GetSalesDocumentCaption(EntryType: Option): Text
    begin
        if GetSalesDocumentType(EntryType) = Enum::"Sales Document Type"::"Credit Memo" then
            exit('Sales Credit Memo');

        exit('Sales Invoice');
    end;

    local procedure IsSalesDocumentPosted(EntryType: Option; DocumentNo: Code[20]): Boolean
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
    begin
        if GetSalesDocumentType(EntryType) = Enum::"Sales Document Type"::"Credit Memo" then
            exit(SalesCrMemoHeader.Get(DocumentNo));

        exit(SalesInvoiceHeader.Get(DocumentNo));
    end;

    local procedure GetSalesValue(EntryType: Option; SourceValue: Decimal): Decimal
    begin
        if GetSalesDocumentType(EntryType) = Enum::"Sales Document Type"::"Credit Memo" then
            exit(Abs(SourceValue));

        exit(SourceValue);
    end;

    local procedure CreateLotTracking(
        SalesLine: Record "Sales Line";
        BatchNo: Code[50])
    var
        CreateReservEntry: Codeunit "Create Reserv. Entry";
        TempReservationEntry: Record "Reservation Entry" temporary;
    begin
        if BatchNo = '' then
            Error(
                'Batch No. must have a value for Item No. %1.',
                SalesLine."No.");

        if SalesLine."No." = '' then
            Error('Item No. must not be blank for tracking.');

        if SalesLine.Quantity <= 0 then
            Error(
                'Quantity must be greater than zero for Item No. %1.',
                SalesLine."No.");

        // Assign existing Batch No.
        TempReservationEntry.Init();
        TempReservationEntry."Lot No." := BatchNo;

        // Create Item Tracking for Sales Invoice Line.
        CreateReservEntry.CreateReservEntryFor(
            Database::"Sales Line",
            SalesLine."Document Type".AsInteger(),
            SalesLine."Document No.",
            '',
            0,
            SalesLine."Line No.",
            SalesLine."Qty. per Unit of Measure",
            SalesLine.Quantity,
            SalesLine."Quantity (Base)",
            TempReservationEntry);

        // Create tracking entry using existing Lot No.
        CreateReservEntry.CreateEntry(
            SalesLine."No.",
            SalesLine."Variant Code",
            SalesLine."Location Code",
            SalesLine.Description,
            0D,
            SalesLine."Shipment Date",
            0,
            Enum::"Reservation Status"::Surplus);
    end;

    local procedure PostSalesInvoice(EntryType: Option; InvoiceNo: Code[20])
    var
        SalesHeader: Record "Sales Header";
        SalesPost: Codeunit "Sales-Post";
    begin
        // FIRST CHECK: Never post an already-posted invoice.

        if IsSalesDocumentPosted(EntryType, InvoiceNo) then
            exit;

        // Find unposted Sales Invoice.
        SalesHeader.Reset();
        SalesHeader.SetRange(
            "Document Type",
            GetSalesDocumentType(EntryType));
        SalesHeader.SetRange("No.", InvoiceNo);

        if not SalesHeader.FindFirst() then
            Error(
                '%1 %2 not found for posting.', GetSalesDocumentCaption(EntryType),
                InvoiceNo);

        SalesHeader.TestField("Sell-to Customer No.");
        SalesHeader.TestField("Posting Date");

        // Post Sales Invoice.
        SalesPost.SetSuppressCommit(true);
        SalesPost.Run(SalesHeader);

        // Verify successful posting.

        if not IsSalesDocumentPosted(EntryType, InvoiceNo) then
            Error(
                '%1 %2 was not posted successfully.', GetSalesDocumentCaption(EntryType),
                InvoiceNo);
    end;

    local procedure UpdatePharmacySaleStatus(
        EntryType: Option;
        DocumentType: Text[50];
        DocumentNo: Code[20];
        IsCreated: Boolean;
        ErrorText: Text)
    var
        PharmacySaleHeader: Record "E3 Pharmacy Sale Header";
    begin
        PharmacySaleHeader.Reset();
        PharmacySaleHeader.SetRange("Entry Type", EntryType);
        PharmacySaleHeader.SetRange("Document Type", DocumentType);
        PharmacySaleHeader.SetRange("Document Number", DocumentNo);

        if PharmacySaleHeader.FindFirst() then begin
            PharmacySaleHeader."Is Created" := IsCreated;
            PharmacySaleHeader."Error Description" :=
                CopyStr(
                    ErrorText,
                    1,
                    MaxStrLen(PharmacySaleHeader."Error Description"));

            PharmacySaleHeader.Modify(true);
        end;
    end;

    procedure ManualCreateSalesInvoice(
        EntryType: Option;
        DocumentType: Text[50];
        DocumentNo: Code[20])
    var
        PharmacySaleHeader: Record "E3 Pharmacy Sale Header";
        ErrorDescription: Text;
    begin
        PharmacySaleHeader.SetRange("Entry Type", EntryType);
        PharmacySaleHeader.SetRange("Document Type", DocumentType);
        PharmacySaleHeader.SetRange("Document Number", DocumentNo);
        if not PharmacySaleHeader.FindFirst() then
            Error('Pharmacy Sales Header not found for Document No. %1.', DocumentNo);

        ErrorDescription := ProcessPharmacySaleDocument(PharmacySaleHeader);
        if ErrorDescription = '' then
            Message('%1 %2 created successfully.', GetSalesDocumentCaption(EntryType), DocumentNo)
        else
            Message('%1 %2 could not be created.\Error: %3',
                GetSalesDocumentCaption(EntryType), DocumentNo, ErrorDescription);
    end;
}
