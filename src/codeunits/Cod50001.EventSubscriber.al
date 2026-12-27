codeunit 50001 "E3 HIS Event Subscriber"
{

    [EventSubscriber(ObjectType::Table, Database::"G/L Entry", 'OnAfterCopyGLEntryFromGenJnlLine', '', true, true)]
    local procedure InsertHISFieldGLEntries(GenJournalLine: Record "Gen. Journal Line"; var GLEntry: Record "G/L Entry");
    begin
        GLEntry."E3 Narration" := GenJournalLine."E3 Narration";
        GLEntry."E3 UTR No." := GenJournalLine."E3 UTR No.";
        GLEntry."E3 HIS Module" := GenJournalLine."E3 HIS Module";
        GLEntry."E3 HIS Document Type" := GenJournalLine."E3 HIS Document Type";
        GLEntry."E3 Store Code" := GenJournalLine."E3 Store Code";
        GLEntry."E3 Sub Group Code" := GenJournalLine."E3 Sub Group Code";
        GLEntry."E3 Receipt No." := GenJournalLine."E3 Receipt No.";
        GLEntry."E3 UHID" := GenJournalLine."E3 UHID";
        GLEntry."E3 Patient Name" := GenJournalLine."E3 Patient Name";
        GLEntry."E3 Validation Key" := GenJournalLine."E3 Validation Key";
        GLEntry."E3 Transaction Type" := GenJournalLine."E3 Transaction Type";
        GLEntry."E3 Encounter No." := GenJournalLine."E3 Encounter No.";
        GLEntry."E3 Doctor Name" := GenJournalLine."E3 Doctor Name";
        GLEntry."E3 Speciality" := GenJournalLine."E3 Speciality";
        GLEntry."E3 Sponsor Code" := GenJournalLine."E3 Sponsor Code";
        GLEntry."E3 Sponsor Name" := GenJournalLine."E3 Sponsor Name";
        GLEntry."E3 Payer Code" := GenJournalLine."E3 Payer Code";
        GLEntry."E3 Payer Name" := GenJournalLine."E3 Payer Name";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Cust. Ledger Entry", 'OnAfterCopyCustLedgerEntryFromGenJnlLine', '', false, false)]
    local procedure EDCOnAfterCopyCustLedgerEntryFromGenJnlLine(var CustLedgerEntry: Record "Cust. Ledger Entry"; GenJournalLine: Record "Gen. Journal Line")
    begin
        CustLedgerEntry."E3 HIS Module" := GenJournalLine."E3 HIS Module";
        CustLedgerEntry."E3 HIS Document Type" := GenJournalLine."E3 HIS Document Type";
        CustLedgerEntry."E3 Receipt No." := GenJournalLine."E3 Receipt No.";
        CustLedgerEntry."E3 UHID" := GenJournalLine."E3 UHID";
        CustLedgerEntry."E3 Patient Name" := GenJournalLine."E3 Patient Name";
        CustLedgerEntry."E3 Encounter No." := GenJournalLine."E3 Encounter No.";
        CustLedgerEntry."E3 Doctor Name" := GenJournalLine."E3 Doctor Name";
        CustLedgerEntry."E3 Speciality" := GenJournalLine."E3 Speciality";
        CustLedgerEntry."E3 Sponsor Code" := GenJournalLine."E3 Sponsor Code";
        CustLedgerEntry."E3 Sponsor Name" := GenJournalLine."E3 Sponsor Name";
        CustLedgerEntry."E3 Payer Code" := GenJournalLine."E3 Payer Code";
        CustLedgerEntry."E3 Payer Name" := GenJournalLine."E3 Payer Name";
        CustLedgerEntry."Sales (LCY)" := GenJournalLine."Sales/Purch. (LCY)";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Vendor Ledger Entry", 'OnAfterCopyVendLedgerEntryFromGenJnlLine', '', true, true)]
    local procedure InsertHISFieldVendLedgerEntries(GenJournalLine: Record "Gen. Journal Line"; var VendorLedgerEntry: Record "Vendor Ledger Entry");
    var
        Vendor: Record "vendor";
        VendorBank: Record "Vendor Bank Account";
    begin
        VendorLedgerEntry."E3 Payment Terms Code" := GenJournalLine."Payment Terms Code";
        VendorLedgerEntry."Purchase Order No." := GenJournalLine."Purchase Order No.";
        VendorLedgerEntry."E3 Receipt No." := GenJournalLine."E3 Receipt No.";
        VendorLedgerEntry."E3 UHID" := GenJournalLine."E3 UHID";
        VendorLedgerEntry."E3 Patient Name" := GenJournalLine."E3 Patient Name";
        VendorLedgerEntry."Advance Document No" := GenJournalLine."Document No";
        IF VendorLedgerEntry."Vendor Name" = '' then begin
            IF GenJournalLine."Account Type" = GenJournalLine."Account Type"::Vendor THEN
                IF Vendor.Get(GenJournalLine."Account No.") then
                    VendorLedgerEntry."Vendor Name" := Vendor.Name;

            IF GenJournalLine."Bal. Account Type" = GenJournalLine."Bal. Account Type"::Vendor THEN
                IF Vendor.Get(GenJournalLine."Bal. Account No.") then
                    VendorLedgerEntry."Vendor Name" := Vendor.Name;
        end;

        if GenJournalLine."Recipient Bank Account" = '' then
            exit;

        if not VendorBank.Get(VendorLedgerEntry."Vendor No.", GenJournalLine."Recipient Bank Account") then
            exit;

        VendorLedgerEntry."E3 Bank Account No." := VendorBank."Bank Account No.";
        VendorLedgerEntry."E3 IFSC Code" := VendorBank."E3 IFSC Code";
        VendorLedgerEntry."E3 Branch" := VendorBank."Branch Name";
    end;


    [EventSubscriber(ObjectType::Table, Database::"Detailed CV Ledg. Entry Buffer", 'OnAfterCopyFromGenJnlLine', '', true, true)]

    local procedure InsertPONOFieldDetailedVendorLedgEntry(var DtldCVLedgEntryBuffer: Record "Detailed CV Ledg. Entry Buffer"; GenJnlLine: Record "Gen. Journal Line")
    begin
        DtldCVLedgEntryBuffer."Purchase Order No." := GenJnlLine."Purchase Order No.";
        DtldCVLedgEntryBuffer."Advance Document No" := GenJnlLine."Document No";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Bank Account Ledger Entry", 'OnAfterCopyFromGenJnlLine', '', true, true)]
    local procedure InsertHISFieldBankLedgerEntries(GenJournalLine: Record "Gen. Journal Line"; var BankAccountLedgerEntry: Record "Bank Account Ledger Entry");
    var
        VendorBank: Record "Vendor Bank Account";
        VendorNo: Code[20];
    begin
        BankAccountLedgerEntry."E3 UTR No." := GenJournalLine."E3 UTR No.";
        BankAccountLedgerEntry."E3 Narration" := CopyStr(GenJournalLine."E3 Narration", 1, 150);
        BankAccountLedgerEntry."E3 Narration" := GenJournalLine."E3 Narration";
        BankAccountLedgerEntry."Beneficiary Name" := GenJournalLine."Beneficiary Name";
        if (GenJournalLine."Cheque No." <> '') then
            BankAccountLedgerEntry."Cheque No." := CopyStr(GenJournalLine."Cheque No.", 1, 10);
        if (GenJournalLine."E3 UTR No." <> '') then
            BankAccountLedgerEntry."E3 UTR No." := GenJournalLine."E3 UTR No.";

        if GenJournalLine."Recipient Bank Account" = '' then
            exit;

        if GenJournalLine."Account Type" = GenJournalLine."Account Type"::Vendor then
            VendorNo := GenJournalLine."Account No."
        else
            if GenJournalLine."Bal. Account Type" = GenJournalLine."Bal. Account Type"::Vendor then
                VendorNo := GenJournalLine."Bal. Account No.";

        if VendorNo = '' then
            exit;

        if not VendorBank.Get(VendorNo, GenJournalLine."Recipient Bank Account") then
            exit;

        BankAccountLedgerEntry."Recipient Bank Account" := VendorBank."Bank Account No.";
        BankAccountLedgerEntry."Recipient Bank IFSC Code" := VendorBank."E3 IFSC Code";
        BankAccountLedgerEntry."Recipient Bank Name" := VendorBank.Address;
        BankAccountLedgerEntry."Recipient Branch Name" := VendorBank."Branch Name";
    end;

    [EventSubscriber(ObjectType::CodeUnit, codeUnit::"Purch.-Post", 'OnBeforePostPurchaseDoc', '', true, true)]
    local procedure ModifyConfimationForPurchaseOrderPosting(var PurchaseHeader: Record "Purchase Header"; PreviewMode: Boolean)
    var
        PurchLine: Record "Purchase Line";
    begin

        if PurchaseHeader."Document Type" = PurchaseHeader."Document Type"::Invoice then begin
            if not PurchaseHeader."Bill Handling Invoice Created" then
                exit;

            if PreviewMode then
                PurchaseHeader."Posting Date" := WorkDate();
        end;

        if PurchaseHeader."Posting Date" = 0D then
            Error('Posting Date must be filled before posting the document.');

        if PurchaseHeader."Document Date" > PurchaseHeader."Posting Date" then
            Error('Document Date (%1) cannot be later than Posting Date (%2).', PurchaseHeader."Document Date", PurchaseHeader."Posting Date");

        IF ((PurchaseHeader."Document Type" = PurchaseHeader."Document Type"::Order) or (PurchaseHeader."Document Type" = PurchaseHeader."Document Type"::"Return Order"))
             AND (PurchaseHeader."E3 Item Type" = PurchaseHeader."E3 Item Type"::"Non Pharmacy") then begin
            PurchaseHeader.TestField("Location Code");
            PurchLine.RESET();
            PurchLine.SETRANGE("Document Type", PurchaseHeader."Document Type");
            PurchLine.SETRANGE("Document No.", PurchaseHeader."No.");
            PurchLine.SETRANGE("Buy-from Vendor No.", PurchaseHeader."Buy-from Vendor No.");
            PurchLine.SETRANGE(PurchLine.Type, PurchLine.Type::Item);
            IF PurchLine.FindSet() THEN
                repeat
                    IF PurchLine."Location Code" = '' then
                        Error('You can''t post blank Location Cdoe !');
                    IF (PurchLine."E3 Item Type" = PurchLine."E3 Item Type"::Pharmacy) then
                        Error('You can''t select Pharmacy Item No. %1,Line No. %2,Item Name %3', PurchLine."No.", PurchLine."Line No.", PurchLine.Description);
                until PurchLine.Next() = 0;

        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnAfterCopyGenJnlLineFromSalesHeader', '', false, false)]
    local procedure EDCOnAfterCopyGenJnlLineFromSalesHeader(var GenJournalLine: Record "Gen. Journal Line"; SalesHeader: Record "Sales Header")
    begin
        GenJournalLine."E3 HIS Module" := SalesHeader."E3 HIS Module";
        GenJournalLine."E3 HIS Document Type" := SalesHeader."E3 HIS Document Type";
        GenJournalLine."E3 Receipt No." := SalesHeader."E3 Receipt No.";
        GenJournalLine."E3 UHID" := SalesHeader."E3 UHID";
        GenJournalLine."E3 Patient Name" := SalesHeader."E3 Patient Name";
        GenJournalLine."E3 Encounter No." := SalesHeader."E3 Encounter No.";
        GenJournalLine."E3 Doctor Name" := SalesHeader."E3 Doctor Name";
        GenJournalLine."E3 Speciality" := SalesHeader."E3 Speciality";
        GenJournalLine."E3 Sponsor Code" := SalesHeader."E3 Sponsor Code";
        GenJournalLine."E3 Sponsor Name" := SalesHeader."E3 Sponsor Name";
        GenJournalLine."E3 Payer Code" := SalesHeader."E3 Payer Code";
        GenJournalLine."E3 Payer Name" := SalesHeader."E3 Payer Name";
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPurchInvHeaderInsert', '', false, false)]
    local procedure EDCOnAfterPurchInvHeaderInsert(var PurchHeader: Record "Purchase Header"; var PurchInvHeader: Record "Purch. Inv. Header"; PreviewMode: Boolean)
    var
        GenJnlNarration: Record "Gen. Journal Narration";
        PurchCommentLine: Record "Purch. Comment Line";
    begin
        if PreviewMode then
            exit;

        PurchCommentLine.SetRange("Document Type", PurchHeader."Document Type");
        PurchCommentLine.SetRange("No.", PurchHeader."No.");
        if PurchCommentLine.FindSet() then
            repeat
                GenJnlNarration.Init();
                GenJnlNarration."Journal Template Name" := '';
                GenJnlNarration."Journal Batch Name" := '';
                GenJnlNarration."Document No." := PurchInvHeader."No.";
                GenJnlNarration."Gen. Journal Line No." := 0;
                GenJnlNarration."Line No." := PurchCommentLine."Line No.";
                GenJnlNarration.Narration := PurchCommentLine.Comment;
                GenJnlNarration.Insert();
            until PurchCommentLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post Line", 'OnBeforeInsertGlobalGLEntry', '', false, false)]
    local procedure InitPostedNarration(
        GenJournalLine: Record "Gen. Journal Line";
        var GlobalGLEntry: Record "G/L Entry")
    var
        GenJnlNarration: Record "Gen. Journal Narration";
        PostedNarration: Record "Posted Narration";
    begin

        if (GenJournalLine."Source Code" <> 'PURCHASES') then
            exit;

        if (GenJournalLine."Document Type" = GenJournalLine."Document Type"::" ") or (GenJournalLine."Document No." = '') then
            exit;

        GenJnlNarration.Reset();
        GenJnlNarration.SetRange("Journal Template Name", '');
        GenJnlNarration.SetRange("Journal Batch Name", '');
        GenJnlNarration.SetRange("Document No.", GenJournalLine."Document No.");
        GenJnlNarration.SetFilter("Line No.", '<>%1', 0);
        GenJnlNarration.SetRange("Gen. Journal Line No.", 0);

        PostedNarration.Reset();
        PostedNarration.SetCurrentKey("Transaction No.");
        PostedNarration.SetRange("Transaction No.", GlobalGLEntry."Transaction No.");
        if not PostedNarration.FindFirst() then
            if GenJnlNarration.FindSet() then
                repeat
                    InsertPostedNarrationVouchers(GlobalGLEntry, GenJnlNarration);
                until GenJnlNarration.Next() = 0;
    end;

    local procedure InsertPostedNarrationVouchers(GLEntry: Record "G/L Entry"; PurchCommentLine: Record "Gen. Journal Narration")
    var
        PostedNarration: Record "Posted Narration";
    begin
        PostedNarration.Init();
        PostedNarration."Entry No." := 0;
        PostedNarration."Transaction No." := GLEntry."Transaction No.";
        PostedNarration."Line No." := PurchCommentLine."Line No.";
        PostedNarration."Posting Date" := GLEntry."Posting Date";
        PostedNarration."Document Type" := GLEntry."Document Type";
        PostedNarration."Document No." := GLEntry."Document No.";
        PostedNarration.Narration := PurchCommentLine.Narration;
        PostedNarration.Insert();
    end;

    [EventSubscriber(ObjectType::CodeUnit, codeUnit::"Bank Acc. Recon. Post (Yes/No)", OnBeforeBankAccReconPostYesNo, '', true, true)]
    local procedure InsetBankAccReconLine(var BankAccReconciliation: Record "Bank Acc. Reconciliation")
    var
        BankAccRecLine: Record "Bank Acc. Reconciliation Line";
        BankAccStatmentLine: Record "Bank Account Statement Line";
    begin
        BankAccStatmentLine."E3 UTR No." := BankAccRecLine."E3 UTR No.";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPurchCrMemoHeaderInsert', '', false, false)]
    local procedure EDCOnAfterPurchCrMemoHeaderInsert(var PurchHeader: record "Purchase Header"; var PurchCrMemoHdr: Record "Purch. Cr. Memo Hdr."; PreviewMode: Boolean)
    var
        RefInvoiceNo: Record "Reference Invoice No.";
    begin
        RefInvoiceNo.Reset();
        RefInvoiceNo.SetRange("Document No.", PurchHeader."No.");
        if RefInvoiceNo.Find('-') then
            PurchCrMemoHdr."Reference Invoice No." := RefInvoiceNo."Alternate Ref. Invoice No.";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterValidateEvent', 'Location Code', false, false)]
    local procedure OnAfterValidateLocationCode(var Rec: Record "Purchase Header"; var xRec: Record "Purchase Header")
    var
        LocationRec: Record Location;
    begin
        if Rec."Location Code" = '' then begin
            Rec."W/S DL No." := '';
            Rec."Retail DL No." := '';
            exit;
        end;

        if LocationRec.Get(Rec."Location Code") then begin
            Rec."W/S DL No." := LocationRec."W/S DL No.";
            Rec."Retail DL No." := LocationRec."Retail DL No.";
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnAfterGetRefTable', '', false, false)]
    local procedure UploadAttachmentIndent(DocumentAttachment: Record "Document Attachment"; var RecRef: RecordRef)
    var
        IndentHeader: Record "E3 Indent Header";
    begin
        Case DocumentAttachment."Table ID" of
            Database::"E3 Indent Header":
                begin
                    RecRef.Open(Database::"E3 Indent Header");
                    if IndentHeader.Get(DocumentAttachment."No.") then RecRef.GetTable(IndentHeader);
                end;
        End;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnAfterTableHasNumberFieldPrimaryKey', '', false, false)]
    local procedure SetPrimaryKeyForIndentAttachment(TableNo: Integer; var FieldNo: Integer; var Result: Boolean)
    begin
        if TableNo <> Database::"E3 Indent Header" then exit;
        FieldNo := 1;
        Result := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnCopyAttachmentsOnAfterSetFromParameters', '', false, false)]
    local procedure EDCSetIndenttoCopy(FromRecRef: RecordRef; var FromDocumentAttachment: Record "Document Attachment")
    var
        FromFieldRef: FieldRef;
        FromNo: Code[20];
    begin
        case FromRecRef.Number() of
            Database::"E3 Indent Header":
                begin
                    FromFieldRef := FromRecRef.Field(1);
                    FromNo := FromFieldRef.Value();
                    FromDocumentAttachment.SetRange("No.", FromNo);
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnCopyAttachmentsOnAfterSetDocumentFlowFilter', '', false, false)]
    local procedure EDCRemoveFilterFromAttachment(FromRecRef: RecordRef; var FromDocumentAttachment: Record "Document Attachment")
    begin
        If FromRecRef.Number <> Database::"E3 Indent Header" then exit;
        FromDocumentAttachment.SetRange("Document Flow Purchase");
    end;
    //copy attachments
    Procedure DocAttachFlowFromIndentToPurchase(var Indent: Record "E3 Indent Header"; var PurchaseHeader: Record "Purchase Header")
    var
        DocumentAttachmentMgmt: Codeunit "Document Attachment Mgmt";
        FromRecRef: RecordRef;
        ToRecRef: RecordRef;
    begin
        if Indent."Document No." = '' then exit;
        if Indent.IsTemporary() then exit;
        if PurchaseHeader."No." = '' then exit;
        if PurchaseHeader.IsTemporary() then exit;
        FromRecRef.GetTable(Indent);
        ToRecRef.GetTable(PurchaseHeader);
        DocumentAttachmentMgmt.CopyAttachments(FromRecRef, ToRecRef);
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt",
 'OnAfterGetRefTable', '', false, false)]
    local procedure UploadAttachmentGatePass(DocumentAttachment: Record "Document Attachment"; var RecRef: RecordRef)
    var
        GateEntryHeader: Record "E3 Gate Entry Header";
        PostedGateEntryHeader: Record "E3 Posted Gate Entry Header";
    begin
        case DocumentAttachment."Table ID" of
            Database::"E3 Gate Entry Header":
                begin
                    GateEntryHeader.SetRange("Document No.", DocumentAttachment."No.");
                    if GateEntryHeader.FindFirst() then
                        RecRef.GetTable(GateEntryHeader);
                end;

            Database::"E3 Posted Gate Entry Header":
                begin
                    PostedGateEntryHeader.SetRange("Document No.", DocumentAttachment."No.");
                    if PostedGateEntryHeader.FindFirst() then
                        RecRef.GetTable(PostedGateEntryHeader);
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnAfterTableHasNumberFieldPrimaryKey', '', false, false)]
    local procedure SetPrimaryKeyForGatePassAttachment(TableNo: Integer; var FieldNo: Integer; var Result: Boolean)
    begin
        if TableNo <> Database::"E3 Gate Entry Header" then exit;
        FieldNo := 4;
        Result := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnCopyAttachmentsOnAfterSetFromParameters', '', false, false)]
    local procedure E3SetGatePasstoCopy(FromRecRef: RecordRef; var FromDocumentAttachment: Record "Document Attachment")
    var
        FromFieldRef: FieldRef;
        FromNo: Code[20];
    begin
        case FromRecRef.Number() of
            Database::"E3 Gate Entry Header":
                begin
                    FromFieldRef := FromRecRef.Field(1);
                    FromNo := FromFieldRef.Value();
                    FromDocumentAttachment.SetRange("No.", FromNo);
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnCopyAttachmentsOnAfterSetDocumentFlowFilter', '', false, false)]
    local procedure E3RemoveFilterFromAttachment(FromRecRef: RecordRef; var FromDocumentAttachment: Record "Document Attachment")
    begin
        If FromRecRef.Number <> Database::"E3 Gate Entry Header" then exit;
        FromDocumentAttachment.SetRange("Document Flow Purchase");
    end;
    //copy attachments
    procedure DocAttachFlowFromGatePassToPostedGatePass(
    var GatePass: Record "E3 Gate Entry Header";
    var PostedGatePass: Record "E3 Posted Gate Entry Header")
    var
        DocumentAttachmentMgmt: Codeunit "Document Attachment Mgmt";
        FromRecRef: RecordRef;
        ToRecRef: RecordRef;
    begin
        FromRecRef.GetTable(GatePass);
        ToRecRef.GetTable(PostedGatePass);

        DocumentAttachmentMgmt.CopyAttachments(FromRecRef, ToRecRef);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReopenPurchaseDoc', '', false, false)]
    local procedure OnBeforeReopenPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; PreviewMode: Boolean)
    var
        ArchiveManagement: Codeunit ArchiveManagement;
    begin
        // Ensure archiving runs only when running normally (not during posting previews)
        if PreviewMode then
            exit;

        // Archive the document silently before the status changes back to Open
        ArchiveManagement.AutoArchivePurchDocument(PurchaseHeader);
    end;


    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines",
     'OnAfterOnClosePage', '', false, false)]
    local procedure ItemTrackingLinesOnAfterClosePage(
     var TrackingSpecification: Record "Tracking Specification";
     CurrentRunMode: Enum "Item Tracking Run Mode";
     CurrentSourceType: Integer;
     CurrentSourceRowID: Text[250];
     SecondSourceRowID: Text[250])
    begin
        if CurrentSourceType <> Database::"Sales Line" then
            exit;

        UpdateSalesLineBatch(
            CurrentSourceRowID,
            TrackingSpecification);
    end;


    local procedure UpdateSalesLineBatch(
        SourceID: Text;
        TrackingSpecification: Record "Tracking Specification")
    var
        SalesLine: Record "Sales Line";
        ReservationEntry: Record "Reservation Entry";
        LotNoInfo: Record "Lot No. Information";
        LotNo: Code[50];
        ExpiryDate: Date;
    begin
        // Only Sales Lines
        if TrackingSpecification."Source Type" <> Database::"Sales Line" then
            exit;

        if TrackingSpecification."Source ID" = '' then
            exit;

        SalesLine.Reset();
        SalesLine.SetRange(
            "Document Type",
            TrackingSpecification."Source Subtype");
        SalesLine.SetRange(
            "Document No.",
            TrackingSpecification."Source ID");
        SalesLine.SetRange(
            "Line No.",
            TrackingSpecification."Source Ref. No.");

        if not SalesLine.FindFirst() then
            exit;

        ReservationEntry.Reset();
        ReservationEntry.SetRange(
            "Source Type",
            Database::"Sales Line");
        ReservationEntry.SetRange(
            "Source Subtype",
            TrackingSpecification."Source Subtype");
        ReservationEntry.SetRange(
            "Source ID",
            TrackingSpecification."Source ID");
        ReservationEntry.SetRange(
            "Source Ref. No.",
            TrackingSpecification."Source Ref. No.");
        ReservationEntry.SetRange(
            "Item No.",
            SalesLine."No.");
        ReservationEntry.SetFilter(
            "Lot No.",
            '<>%1',
            '');

        if ReservationEntry.FindFirst() then begin

            LotNo := ReservationEntry."Lot No.";

            LotNoInfo.Reset();
            LotNoInfo.SetRange("Item No.", SalesLine."No.");
            LotNoInfo.SetRange("Lot No.", LotNo);

            if LotNoInfo.FindFirst() then
                ExpiryDate := LotNoInfo."Expairy Date";

        end;

        if (SalesLine."Batch No." <> LotNo) or
           (SalesLine."Expiry Date" <> ExpiryDate)
        then begin

            SalesLine."Batch No." := LotNo;
            SalesLine."Expiry Date" := ExpiryDate;

            SalesLine.Modify(false);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeSalesShptLineInsert', '', false, false)]
    local procedure OnBeforeSalesShptLineInsert(var SalesShptLine: Record "Sales Shipment Line"; SalesShptHeader: Record "Sales Shipment Header"; SalesLine: Record "Sales Line"; CommitIsSuppressed: Boolean; PostedWhseShipmentLine: Record "Posted Whse. Shipment Line"; SalesHeader: Record "Sales Header"; WhseShip: Boolean; WhseReceive: Boolean; ItemLedgShptEntryNo: Integer; xSalesLine: record "Sales Line"; var TempSalesLineGlobal: record "Sales Line" temporary; var IsHandled: Boolean)


    begin
        // Transfer the value from Sales Line to Sales Shipment Line
        SalesShptLine."E3 Indent Line" := SalesLine."E3 Indent Line";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeSalesInvHeaderInsert', '', false, false)]
    local procedure OnBeforeSalesInvHeaderInsert(var SalesHeader: Record "Sales Header"; var SalesInvHeader: Record "Sales Invoice Header")
    begin
        SalesInvHeader."Voucher Type" := SalesHeader."Voucher Type";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforeSalesShptHeaderInsert', '', false, false)]
    local procedure OnBeforeSalesShptHeaderInsert(var SalesShptHeader: Record "Sales Shipment Header"; SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean; var IsHandled: Boolean; var TempWhseRcptHeader: Record "Warehouse Receipt Header" temporary; WhseReceive: Boolean; var TempWhseShptHeader: Record "Warehouse Shipment Header" temporary; WhseShip: Boolean; InvtPickPutaway: Boolean)
    begin
        SalesShptHeader."Voucher Type" := SalesHeader."Voucher Type";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforePurchInvHeaderInsert', '', false, false)]
    local procedure OnBeforePurchInvHeaderInsert(var PurchHeader: Record "Purchase Header"; var PurchInvHeader: Record "Purch. Inv. Header")
    begin
        PurchInvHeader."Voucher Type" := PurchHeader."Voucher Type";
        if (PurchHeader."Document Type" = PurchHeader."Document Type"::Invoice) and
       (PurchHeader."JIMS Due Date" <> 0D)
    then
            PurchInvHeader."Due Date" := PurchHeader."JIMS Due Date";
    end;

    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post (Yes/No)", 'OnBeforeConfirmPost', '', false, false)]
    // local procedure OnBeforeConfirmPost(var PurchaseHeader: Record "Purchase Header"; var HideDialog: Boolean; var IsHandled: Boolean)
    // var
    //     PostInvoiceQst: Label 'Do you want to post the Invoice?';
    // begin
    //     // Apply logic only to Purchase Orders
    //     if PurchaseHeader."Document Type" = PurchaseHeader."Document Type"::Order then begin

    //         // Ask user for confirmation to post Invoice only
    //         if not Confirm(PostInvoiceQst, false) then
    //             Error(''); // Stop process if user clicks No

    //         // Explicitly set Receive to FALSE and Invoice to TRUE
    //         PurchaseHeader.Receive := false;
    //         PurchaseHeader.Invoice := true;

    //         // Hide the standard "Receive / Invoice / Receive and Invoice" selection dialog
    //         HideDialog := true;
    //     end;
    // end;
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"User Setup Management", 'OnBeforeCheckRespCenter2', '', false, false)]
    local procedure BypassCheckRespCenter(DocType: Option Sales,Purchase,Service; AccRespCenter: Code[10]; UserCode: Code[50]; var IsHandled: Boolean; var Result: Boolean)
    var
        Context: Codeunit "E3 PO Creation Context";
    begin
        // Only bypass if triggered from your custom Codeunit
        if Context.IsBypassActive() then begin
            Result := true;
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"Item Tracking Lines",
       'OnAfterOnClosePage', '', false, false)]
    local procedure ItemTrackingLinesOnAfterClosePages(
       var TrackingSpecification: Record "Tracking Specification";
       CurrentRunMode: Enum "Item Tracking Run Mode";
       CurrentSourceType: Integer;
       CurrentSourceRowID: Text[250];
       SecondSourceRowID: Text[250])
    begin
        // Only Purchase Line
        if CurrentSourceType <> Database::"Purchase Line" then
            exit;

        UpdatePurchaseReturnLine(
            TrackingSpecification,
            CurrentSourceType);
    end;


    local procedure UpdatePurchaseReturnLine(
        TrackingSpecification: Record "Tracking Specification";
        CurrentSourceType: Integer)
    var
        PurchaseLine: Record "Purchase Line";
        ReservationEntry: Record "Reservation Entry";
        LotNoInfo: Record "Lot No. Information";
        LotNo: Code[50];
        ExpiryDate: Date;
    begin
        // Only Purchase Lines
        if CurrentSourceType <> Database::"Purchase Line" then
            exit;

        if TrackingSpecification."Source Type" <> Database::"Purchase Line" then
            exit;

        if TrackingSpecification."Source ID" = '' then
            exit;

        if TrackingSpecification."Source Ref. No." = 0 then
            exit;

        // Only Purchase Return Order
        PurchaseLine.Reset();
        PurchaseLine.SetRange(
            "Document Type",
            PurchaseLine."Document Type"::"Return Order");
        PurchaseLine.SetRange(
            "Document No.",
            TrackingSpecification."Source ID");
        PurchaseLine.SetRange(
            "Line No.",
            TrackingSpecification."Source Ref. No.");

        if not PurchaseLine.FindFirst() then
            exit;

        // Get Reservation Entry
        ReservationEntry.Reset();
        ReservationEntry.SetRange(
            "Source Type",
            Database::"Purchase Line");
        ReservationEntry.SetRange(
            "Source Subtype",
            PurchaseLine."Document Type");
        ReservationEntry.SetRange(
            "Source ID",
            PurchaseLine."Document No.");
        ReservationEntry.SetRange(
            "Source Ref. No.",
            PurchaseLine."Line No.");
        ReservationEntry.SetRange(
            "Item No.",
            PurchaseLine."No.");
        ReservationEntry.SetFilter(
            "Lot No.",
            '<>%1',
            '');

        if ReservationEntry.FindFirst() then begin

            LotNo := ReservationEntry."Lot No.";

            // Get expiry date from Lot No. Information
            LotNoInfo.Reset();
            LotNoInfo.SetRange(
                "Item No.",
                PurchaseLine."No.");
            LotNoInfo.SetRange(
                "Lot No.",
                LotNo);

            if LotNoInfo.FindFirst() then
                ExpiryDate := LotNoInfo."Expairy Date";
        end;

        // Update only if value is changed
        if (PurchaseLine."Batch No." <> LotNo) or
           (PurchaseLine."Expiry Date" <> ExpiryDate)
        then begin

            PurchaseLine."Batch No." := CopyStr(
                LotNo,
                1,
                MaxStrLen(PurchaseLine."Batch No."));

            PurchaseLine."Expiry Date" := ExpiryDate;

            PurchaseLine.Modify(false);
        end;

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforePurchRcptHeaderInsert', '', false, false)]
    local procedure OnBeforePurchRcptHeaderInsert(var PurchRcptHeader: Record "Purch. Rcpt. Header"; var PurchaseHeader: Record "Purchase Header"; CommitIsSupressed: Boolean)
    begin
        PurchRcptHeader."Vendor Invoice No." := PurchaseHeader."Vendor Invoice No.";
        PurchRcptHeader."Capex Order" := PurchaseHeader."Capex Order";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnAfterCheckItemApprovalsWorkflowEnabled', '', false, false)]
    local procedure OnCheckItemApprovalsWorkflowEnabled(var Item: Record Item)
    var
    begin
        // 1. Run mandatory fields check
        Item.CheckMandatoryFields();

        // 2. Validate Item Make Code rule

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSendItemForApproval', '', false, false)]
    local procedure OnSendItemForApproval(var Item: Record Item)
    var
        ApprovalEntry: Record "Approval Entry";
        ItemRecordId: RecordId;
        HasOpenApproval: Boolean;
    begin
        ItemRecordId := Item.RecordId;

        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Record ID to Approve", ItemRecordId);

        if ApprovalEntry.FindSet() then begin
            repeat
                if ApprovalEntry.Status = ApprovalEntry.Status::Open then
                    HasOpenApproval := true;
            until ApprovalEntry.Next() = 0;

            if HasOpenApproval then
                Item.Status := Item.Status::"Pending Approval"
            else
                Item.Status := Item.Status::Approved;

            Item.Modify(true);
        end else begin
            // No approval entries found yet; keep the Item pending approval.
            Item.Status := Item.Status::"Pending Approval";
            Item.Modify(true);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    local procedure UpdateItemStatusFromLastApprovalEntry(
    var ApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        Item: Record Item;
        LastApprovalEntry: Record "Approval Entry";
    begin
        if not RecRef.Get(ApprovalEntry."Record ID to Approve") then
            exit;

        if RecRef.Number <> Database::Item then
            exit;

        RecRef.SetTable(Item);

        // Find the latest approval entry for this Item
        LastApprovalEntry.Reset();
        LastApprovalEntry.SetRange(
            "Record ID to Approve",
            ApprovalEntry."Record ID to Approve");

        LastApprovalEntry.SetCurrentKey("Entry No.");

        if LastApprovalEntry.FindLast() then begin
            // Map the latest Approval Entry status to Item status
            case LastApprovalEntry.Status of
                LastApprovalEntry.Status::Open:
                    Item.Status := Item.Status::"Pending Approval";

                LastApprovalEntry.Status::Approved:
                    Item.Status := Item.Status::Approved;

                LastApprovalEntry.Status::Rejected:
                    Item.Status := Item.Status::Rejected;

                LastApprovalEntry.Status::Canceled:
                    Item.Status := Item.Status::Created;
            end;

            Item.Modify(true);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnCancelItemApprovalRequest', '', false, false)]
    local procedure OnCancelItemApprovalRequest(var Item: Record Item)
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        // Find the approval entries for this Item
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Record ID to Approve", Item.RecordId);
        ApprovalEntry.SetRange(Status, ApprovalEntry.Status::Canceled);

        // If an Open approval entry exists after cancellation,
        // reset the Item status to Created
        if ApprovalEntry.FindFirst() then begin
            Item.Status := Item.Status::Created;
            Item.Modify(true);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    local procedure UpdateItemStatusOnApprovalRejection(
        var ApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        Item: Record Item;
    begin
        if not RecRef.Get(ApprovalEntry."Record ID to Approve") then
            exit;

        if RecRef.Number <> Database::Item then
            exit;

        RecRef.SetTable(Item);

        Item.Status := Item.Status::Rejected;
        Item.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Purchase Document", 'OnBeforeReleasePurchaseDoc', '', false, false)]
    local procedure OnBeforeReleasePurchaseDoc(
        var PurchaseHeader: Record "Purchase Header";
        PreviewMode: Boolean;
        var SkipCheckReleaseRestrictions: Boolean;
        var IsHandled: Boolean;
        SkipWhseRequestOperations: Boolean)
    begin
        if PurchaseHeader."Document Type" = PurchaseHeader."Document Type"::"Return Order"
        then
            PurchaseHeader.TestField("Reason Code");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSendVendorForApproval', '', false, false)]
    local procedure OnSendVendorForApproval(var Vendor: Record Vendor)
    var
        VendorToUpdate: Record Vendor;
        ApprovalEntry: Record "Approval Entry";
        LatestSentDateTime: DateTime;
        HasLatestEntry: Boolean;
    begin
        if not VendorToUpdate.Get(Vendor."No.") then
            exit;

        // Find the latest approval request for this Vendor.
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Record ID to Approve", Vendor.RecordId);

        if ApprovalEntry.FindSet() then
            repeat
                if (not HasLatestEntry) or
                   (ApprovalEntry."Date-Time Sent for Approval" > LatestSentDateTime)
                then begin
                    LatestSentDateTime := ApprovalEntry."Date-Time Sent for Approval";
                    HasLatestEntry := true;
                end;
            until ApprovalEntry.Next() = 0;

        // New submission starts as Pending Approval.
        VendorToUpdate.Status := VendorToUpdate.Status::"Pending Approval";

        // If the latest request was automatically approved,
        // immediately set Vendor to Approved.
        if HasLatestEntry then begin
            ApprovalEntry.Reset();
            ApprovalEntry.SetRange("Record ID to Approve", Vendor.RecordId);
            ApprovalEntry.SetRange("Date-Time Sent for Approval", LatestSentDateTime);

            if ApprovalEntry.FindSet() then begin
                if ApprovalEntry.Status = ApprovalEntry.Status::Rejected then
                    VendorToUpdate.Status := VendorToUpdate.Status::Rejected
                else begin
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then
                        VendorToUpdate.Status := VendorToUpdate.Status::"Pending Approval"
                    else begin
                        if ApprovalEntry.Status = ApprovalEntry.Status::Approved then begin
                            VendorToUpdate.Status := VendorToUpdate.Status::Approved;

                            repeat
                                if ApprovalEntry.Status <> ApprovalEntry.Status::Approved then begin
                                    VendorToUpdate.Status := VendorToUpdate.Status::"Pending Approval";
                                    exit;
                                end;
                            until ApprovalEntry.Next() = 0;
                        end;
                    end;
                end;
            end;
        end;

        VendorToUpdate.Modify(true);
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    local procedure OnApproveApprovalRequest(
        var ApprovalEntry: Record "Approval Entry")
    begin
        UpdateVendorStatusFromCurrentRequest(ApprovalEntry);
        UpdateGenJournalLineStatusFromCurrentRequest(ApprovalEntry);
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    local procedure OnRejectApprovalRequest(var ApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        Vendor: Record Vendor;
        VendorToUpdate: Record Vendor;
    begin
        if not RecRef.Get(ApprovalEntry."Record ID to Approve") then
            exit;

        if RecRef.Number <> Database::Vendor then
            exit;

        RecRef.SetTable(Vendor);

        if not VendorToUpdate.Get(Vendor."No.") then
            exit;

        VendorToUpdate.Status := VendorToUpdate.Status::Rejected;
        VendorToUpdate.Modify(true);
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnCancelVendorApprovalRequest', '', false, false)]
    local procedure OnCancelVendorApprovalRequest(var Vendor: Record Vendor)
    var
        VendorToUpdate: Record Vendor;
    begin
        if not VendorToUpdate.Get(Vendor."No.") then
            exit;

        VendorToUpdate.Status := VendorToUpdate.Status::Created;
        VendorToUpdate.Modify(true);
    end;


    local procedure UpdateVendorStatusFromCurrentRequest(
        CurrentApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        Vendor: Record Vendor;
        VendorToUpdate: Record Vendor;
        ApprovalEntry: Record "Approval Entry";
        LatestSentDateTime: DateTime;
        HasLatestEntry: Boolean;
        HasOpenApproval: Boolean;
        HasRejectedApproval: Boolean;
        HasApprovedApproval: Boolean;
    begin
        if not RecRef.Get(CurrentApprovalEntry."Record ID to Approve") then
            exit;

        if RecRef.Number <> Database::Vendor then
            exit;

        RecRef.SetTable(Vendor);

        if not VendorToUpdate.Get(Vendor."No.") then
            exit;

        // Find the latest approval request.
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange(
            "Record ID to Approve",
            CurrentApprovalEntry."Record ID to Approve");

        if ApprovalEntry.FindSet() then
            repeat
                if (not HasLatestEntry) or
                   (ApprovalEntry."Date-Time Sent for Approval" > LatestSentDateTime)
                then begin
                    LatestSentDateTime :=
                        ApprovalEntry."Date-Time Sent for Approval";
                    HasLatestEntry := true;
                end;
            until ApprovalEntry.Next() = 0;

        if not HasLatestEntry then
            exit;

        // Evaluate entries from the latest request only.
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange(
            "Record ID to Approve",
            CurrentApprovalEntry."Record ID to Approve");
        ApprovalEntry.SetRange(
            "Date-Time Sent for Approval",
            LatestSentDateTime);

        if ApprovalEntry.FindSet() then
            repeat
                if ApprovalEntry."Entry No." = CurrentApprovalEntry."Entry No." then begin
                    if CurrentApprovalEntry.Status = CurrentApprovalEntry.Status::Open then
                        HasOpenApproval := true;
                    if CurrentApprovalEntry.Status = CurrentApprovalEntry.Status::Rejected then
                        HasRejectedApproval := true;
                    if CurrentApprovalEntry.Status = CurrentApprovalEntry.Status::Approved then
                        HasApprovedApproval := true;
                end else begin
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then
                        HasOpenApproval := true;
                    if ApprovalEntry.Status = ApprovalEntry.Status::Rejected then
                        HasRejectedApproval := true;
                    if ApprovalEntry.Status = ApprovalEntry.Status::Approved then
                        HasApprovedApproval := true;
                end;
            until ApprovalEntry.Next() = 0;

        if HasRejectedApproval then
            VendorToUpdate.Status := VendorToUpdate.Status::Rejected
        else
            if HasOpenApproval then
                VendorToUpdate.Status := VendorToUpdate.Status::"Pending Approval"
            else
                if HasApprovedApproval then
                    VendorToUpdate.Status := VendorToUpdate.Status::Approved
                else
                    VendorToUpdate.Status := VendorToUpdate.Status::"Pending Approval";

        VendorToUpdate.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSendGeneralJournalLineForApproval', '', false, false)]
    local procedure OnSendGeneralJournalLineForApproval(
        var GenJournalLine: Record "Gen. Journal Line")
    var
        GenJournalLineToUpdate: Record "Gen. Journal Line";
        ApprovalEntry: Record "Approval Entry";
        LatestSentDateTime: DateTime;
        HasLatestEntry: Boolean;
    begin
        if not GenJournalLineToUpdate.Get(
            GenJournalLine."Journal Template Name",
            GenJournalLine."Journal Batch Name",
            GenJournalLine."Line No.")
        then
            exit;

        // Find the latest approval request for this General Journal Line.
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Record ID to Approve", GenJournalLine.RecordId);

        if ApprovalEntry.FindSet() then
            repeat
                if (not HasLatestEntry) or
                   (ApprovalEntry."Date-Time Sent for Approval" > LatestSentDateTime)
                then begin
                    LatestSentDateTime := ApprovalEntry."Date-Time Sent for Approval";
                    HasLatestEntry := true;
                end;
            until ApprovalEntry.Next() = 0;

        // New submission starts as Pending Approval.
        GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::"Pending Approval";

        if HasLatestEntry then begin
            ApprovalEntry.Reset();
            ApprovalEntry.SetRange("Record ID to Approve", GenJournalLine.RecordId);
            ApprovalEntry.SetRange("Date-Time Sent for Approval", LatestSentDateTime);

            if ApprovalEntry.FindSet() then begin
                if ApprovalEntry.Status = ApprovalEntry.Status::Rejected then
                    GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::Rejected
                else
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then
                        GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::"Pending Approval"
                    else
                        if ApprovalEntry.Status = ApprovalEntry.Status::Approved then begin
                            GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::Approved;

                            repeat
                                if ApprovalEntry.Status <>
                                   ApprovalEntry.Status::Approved
                                then begin
                                    GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::"Pending Approval";
                                    break;
                                end;
                            until ApprovalEntry.Next() = 0;
                        end;
            end;
        end;

        GenJournalLineToUpdate.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnApproveApprovalRequest', '', false, false)]
    local procedure OnApproveGeneralJournalLineApproval(
        var ApprovalEntry: Record "Approval Entry")
    begin
        UpdateGenJournalLineStatusFromCurrentRequest(ApprovalEntry);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnRejectApprovalRequest', '', false, false)]
    local procedure OnRejectGeneralJournalLineApproval(
        var ApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        GenJournalLine: Record "Gen. Journal Line";
        GenJournalLineToUpdate: Record "Gen. Journal Line";
    begin
        if not RecRef.Get(ApprovalEntry."Record ID to Approve") then
            exit;

        if RecRef.Number <> Database::"Gen. Journal Line" then
            exit;

        RecRef.SetTable(GenJournalLine);

        if not GenJournalLineToUpdate.Get(
            GenJournalLine."Journal Template Name",
            GenJournalLine."Journal Batch Name",
            GenJournalLine."Line No.")
        then
            exit;

        GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::Rejected;
        GenJournalLineToUpdate.Modify(true);
    end;

    local procedure UpdateGenJournalLineStatusFromCurrentRequest(
    CurrentApprovalEntry: Record "Approval Entry")
    var
        RecRef: RecordRef;
        GenJournalLine: Record "Gen. Journal Line";
        GenJournalLineToUpdate: Record "Gen. Journal Line";
        ApprovalEntry: Record "Approval Entry";
        LatestSentDateTime: DateTime;
        HasLatestEntry: Boolean;
        HasOpenApproval: Boolean;
        HasRejectedApproval: Boolean;
        HasApprovedApproval: Boolean;
    begin
        if not RecRef.Get(CurrentApprovalEntry."Record ID to Approve") then
            exit;

        if RecRef.Number <> Database::"Gen. Journal Line" then
            exit;

        RecRef.SetTable(GenJournalLine);

        if not GenJournalLineToUpdate.Get(
            GenJournalLine."Journal Template Name",
            GenJournalLine."Journal Batch Name",
            GenJournalLine."Line No.")
        then
            exit;

        // Find the latest approval request.
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Record ID to Approve", CurrentApprovalEntry."Record ID to Approve");

        if ApprovalEntry.FindSet() then
            repeat
                if (not HasLatestEntry) or
                   (ApprovalEntry."Date-Time Sent for Approval" > LatestSentDateTime)
                then begin
                    LatestSentDateTime :=
                        ApprovalEntry."Date-Time Sent for Approval";
                    HasLatestEntry := true;
                end;
            until ApprovalEntry.Next() = 0;

        if not HasLatestEntry then
            exit;

        // Evaluate entries from the latest request only.
        ApprovalEntry.Reset();
        ApprovalEntry.SetRange("Record ID to Approve", CurrentApprovalEntry."Record ID to Approve");
        ApprovalEntry.SetRange("Date-Time Sent for Approval", LatestSentDateTime);

        if ApprovalEntry.FindSet() then
            repeat
                if ApprovalEntry."Entry No." = CurrentApprovalEntry."Entry No."
                then begin
                    if CurrentApprovalEntry.Status = CurrentApprovalEntry.Status::Open
                    then
                        HasOpenApproval := true;

                    if CurrentApprovalEntry.Status = CurrentApprovalEntry.Status::Rejected
                    then
                        HasRejectedApproval := true;

                    if CurrentApprovalEntry.Status = CurrentApprovalEntry.Status::Approved
                    then
                        HasApprovedApproval := true;
                end else begin
                    if ApprovalEntry.Status = ApprovalEntry.Status::Open then
                        HasOpenApproval := true;

                    if ApprovalEntry.Status = ApprovalEntry.Status::Rejected then
                        HasRejectedApproval := true;

                    if ApprovalEntry.Status = ApprovalEntry.Status::Approved then
                        HasApprovedApproval := true;
                end;
            until ApprovalEntry.Next() = 0;

        if HasRejectedApproval then
            GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::Rejected
        else
            if HasOpenApproval then
                GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::"Pending Approval"
            else
                if HasApprovedApproval then
                    GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::Approved
                else
                    GenJournalLineToUpdate.Status := GenJournalLineToUpdate.Status::"Pending Approval";

        GenJournalLineToUpdate.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPostPurchaseDoc', '', false, false)]
    local procedure OnBeforePostPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; PurchRcpHdrNo: Code[20]; RetShptHdrNo: Code[20]; PurchInvHdrNo: Code[20]; PurchCrMemoHdrNo: Code[20]; CommitIsSupressed: Boolean)

    var
        PurchaseLine: Record "Purchase Line";
    begin
        // Loop through lines of the order being posted and ensure Qty. to Receive accounts for Short Close
        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        if PurchaseLine.FindSet() then
            repeat
                if PurchaseLine."Short Close Qty" > 0 then begin
                    PurchaseLine."Qty. to Receive" := PurchaseLine."Outstanding Quantity" - PurchaseLine."Short Close Qty";
                    if PurchaseLine."Qty. to Receive" < 0 then
                        PurchaseLine."Qty. to Receive" := 0;

                    PurchaseLine."Qty. to Receive (Base)" := PurchaseLine."Qty. to Receive" * PurchaseLine."Qty. per Unit of Measure";
                    PurchaseLine."Outstanding Quantity" := PurchaseLine."Qty. to Receive";
                    PurchaseLine.Modify();
                end;
            until PurchaseLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforePurchRcptHeaderInsert', '', false, false)]
    local procedure CheckDuplicateReceiptInvoice(
    var PurchRcptHeader: Record "Purch. Rcpt. Header";
    var PurchaseHeader: Record "Purchase Header";
    CommitIsSupressed: Boolean;
    WarehouseReceiptHeader: Record "Warehouse Receipt Header";
    WhseReceive: Boolean;
    WarehouseShipmentHeader: Record "Warehouse Shipment Header";
    WhseShip: Boolean)
    var
        ExistingPurchRcptHeader: Record "Purch. Rcpt. Header";
    begin
        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::Order then
            exit;

        if (PurchaseHeader."Buy-from Vendor No." = '') or
           (PurchaseHeader."Vendor Invoice No." = '') then
            exit;

        ExistingPurchRcptHeader.Reset();
        ExistingPurchRcptHeader.SetRange(
            "Buy-from Vendor No.",
            PurchaseHeader."Buy-from Vendor No.");
        ExistingPurchRcptHeader.SetRange(
            "Vendor Invoice No.",
            PurchaseHeader."Vendor Invoice No.");

        if ExistingPurchRcptHeader.FindFirst() then
            Error(
                'Vendor Invoice No. %1 already exists for Vendor %2 in Purchase Receipt %3.',
                PurchaseHeader."Vendor Invoice No.",
                PurchaseHeader."Buy-from Vendor No.",
                ExistingPurchRcptHeader."No.");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostSalesDoc', '', false, false)]
    local procedure CheckPharmacyAmountonSalesDoc(var SalesHeader: Record "Sales Header")
    var
        CalcStatistics: Codeunit "Calculate Statistics";
        AmountToCustomer: Decimal;
    begin
        if SalesHeader."Document Type" = SalesHeader."Document Type"::Invoice then
            if SalesHeader."Pharmacy Integration" then begin
                CalcStatistics.GetSalesStatisticsAmount(SalesHeader, AmountToCustomer);

                if Abs(SalesHeader."Pharmacy Amount" - AmountToCustomer) > 1 then
                    Error(
                        'Difference between Pharmacy Amount and Sales Invoice Statistics Net Amount cannot be more than 1.');
            end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Copy Document Mgt.", 'OnAfterCopyPurchInvLine', '', false, false)]
    local procedure OnAfterCopyPurchInvLine(
        FromPurchInvLine: Record "Purch. Inv. Line";
        var ToPurchaseLine: Record "Purchase Line";
        ToPurchHeader: Record "Purchase Header")
    begin
        if ToPurchHeader."Document Type" <> ToPurchHeader."Document Type"::"Return Order" then
            exit;

        ToPurchaseLine."Challan No." := FromPurchInvLine."Challan No.";
        ToPurchaseLine."Challan Date" := FromPurchInvLine."Challan Date";
        ToPurchaseLine.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforeTestPurchLine', '', false, false)]
    local procedure SkipCancelledPurchaseLineCheck(var PurchaseLine: Record "Purchase Line"; var IsHandled: Boolean)
    begin
        if not PurchaseLine."Cancelled Line" then
            exit;

        PurchaseLine."Qty. to Receive" := 0;
        PurchaseLine."Qty. to Receive (Base)" := 0;
        PurchaseLine."Qty. to Invoice" := 0;
        PurchaseLine."Qty. to Invoice (Base)" := 0;
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnRunOnBeforePostPurchLine', '', false, false)]
    local procedure SkipCancelledPurchaseLinePosting(var PurchLine: Record "Purchase Line"; var IsHandled: Boolean)
    begin
        if PurchLine."Cancelled Line" then
            IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Qty. to Receive', false, false)]
    local procedure CheckCancelledPurchaseLineQtyToReceive(var Rec: Record "Purchase Line")
    begin
        if Rec."Cancelled Line" and (Rec."Qty. to Receive" <> 0) then
            Error('You cannot receive a cancelled PO line.');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterValidateEvent', 'Qty. to Invoice', false, false)]
    local procedure CheckCancelledPurchaseLineQtyToInvoice(var Rec: Record "Purchase Line")
    begin
        if Rec."Cancelled Line" and (Rec."Qty. to Invoice" <> 0) then
            Error('You cannot invoice a cancelled PO line.');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Undo Purchase Receipt Line", 'OnAfterPurchRcptLineModify', '', false, false)]
    local procedure AppendVendorInvoiceNoSuffixOnUndo(var PurchRcptLine: Record "Purch. Rcpt. Line")
    var
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        VendorInvoiceNo: Text;
        VendorInvoiceNoTooLongErr: Label 'Cannot append R to Vendor Invoice No. on receipt %1 because the field allows only %2 characters.', Comment = '%1 = receipt number, %2 = field length';
    begin
        PurchRcptHeader.LockTable();
        PurchRcptHeader.Get(PurchRcptLine."Document No.");
        VendorInvoiceNo := PurchRcptHeader."Vendor Invoice No.";
        if VendorInvoiceNo = '' then
            exit;
        if CopyStr(VendorInvoiceNo, StrLen(VendorInvoiceNo), 1) = 'R' then
            exit;

        VendorInvoiceNo += 'R';
        if StrLen(VendorInvoiceNo) > MaxStrLen(PurchRcptHeader."Vendor Invoice No.") then
            Error(VendorInvoiceNoTooLongErr, PurchRcptHeader."No.", MaxStrLen(PurchRcptHeader."Vendor Invoice No."));

        PurchRcptHeader."Vendor Invoice No." := VendorInvoiceNo;
        PurchRcptHeader.Modify();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post (Yes/No)",
                     'OnBeforeSelectPostOrderOption', '', false, false)]
    local procedure SelectReceiveOnly(
        var PurchaseHeader: Record "Purchase Header";
        DefaultOption: Integer;
        var Result: Boolean;
        var IsHandled: Boolean)
    var
        PurchasesPayablesSetup: Record "Purchases & Payables Setup";
        ReceiveOptionLbl: Label 'Receive';
    begin
        if IsHandled then
            exit;
        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::Order then
            exit;

        PurchasesPayablesSetup.Get();
        if PurchasesPayablesSetup."Allow Purchase Order Invoicing" then
            exit;

        IsHandled := true;
        Result := Dialog.StrMenu(ReceiveOptionLbl, 1) = 1;
        if not Result then
            exit;

        PurchaseHeader.Receive := true;
        PurchaseHeader.Invoice := false;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post (Yes/No)",
                 'OnBeforeSelectPostReturnOrderOption', '', false, false)]
    local procedure SelectShipOnly(
    var PurchaseHeader: Record "Purchase Header";
    DefaultOption: Integer;
    var Result: Boolean;
    var IsHandled: Boolean)
    var
        PurchasesPayablesSetup: Record "Purchases & Payables Setup";
        ShipOptionLbl: Label 'Ship';
    begin
        if IsHandled then
            exit;

        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::"Return Order" then
            exit;

        PurchasesPayablesSetup.Get();
        if PurchasesPayablesSetup."Allow Purch. Return Invoicing" then
            exit;

        IsHandled := true;
        Result := Dialog.StrMenu(ShipOptionLbl, 1) = 1;
        if not Result then
            exit;

        PurchaseHeader.Ship := true;
        PurchaseHeader.Invoice := false;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnBeforeModifyEvent', '', false, false)]
    local procedure CheckJournalVoucherBeforeModify(var Rec: Record "Gen. Journal Line"; var xRec: Record "Gen. Journal Line"; RunTrigger: Boolean)
    begin
        CheckJournalVoucherCreator(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure CheckJournalVoucherBeforeDelete(var Rec: Record "Gen. Journal Line"; RunTrigger: Boolean)
    begin
        CheckJournalVoucherCreator(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnBeforeRenameEvent', '', false, false)]
    local procedure CheckJournalVoucherBeforeRename(var Rec: Record "Gen. Journal Line"; var xRec: Record "Gen. Journal Line"; RunTrigger: Boolean)
    begin
        CheckJournalVoucherCreator(xRec);
    end;

    local procedure CheckJournalVoucherCreator(JournalLine: Record "Gen. Journal Line")
    var
        JournalTemplate: Record "Gen. Journal Template";
        StoredJournalLine: Record "Gen. Journal Line";
        JournalVoucherCreatorErr: Label 'Only the user who created this journal voucher entry can modify or delete it.';
    begin
        if JournalLine.IsTemporary() then
            exit;

        if not JournalTemplate.Get(JournalLine."Journal Template Name") then
            exit;

        if JournalTemplate.Type <> JournalTemplate.Type::"Journal Voucher" then
            exit;

        if StoredJournalLine.Get(JournalLine."Journal Template Name", JournalLine."Journal Batch Name", JournalLine."Line No.") then
            if StoredJournalLine.SystemCreatedBy <> UserSecurityId() then
                Error(JournalVoucherCreatorErr);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforeValidatePostingAndDocumentDate', '', false, false)]
    local procedure SetInvoicePostingDate(
        var PurchaseHeader: Record "Purchase Header";
        CommitIsSupressed: Boolean)
    begin
        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::Invoice then
            exit;

        if not PurchaseHeader."Bill Handling Invoice Created" then
            exit;

        if PurchaseHeader."Submit to Finance" and PurchaseHeader."Receive Finance" then
            PurchaseHeader."Posting Date" := WorkDate()
        else
            Error('Posting is not allowed. Submit to Finance and Received to Finance must both be enabled.');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Approval Entry",
                 'OnAfterInsertEvent', '', false, false)]
    local procedure AddShortCloseComment(
    var Rec: Record "Approval Entry"; RunTrigger: Boolean)
    var
        PurchaseLine: Record "Purchase Line";
        ShortClosedCommentLbl: Label 'Short Closed line', Locked = true;
        CancelledCommentLbl: Label 'Cancelled PO Line', Locked = true;
    begin
        if Rec.IsTemporary() then
            exit;

        if Rec."Table ID" <> Database::"Purchase Header" then
            exit;

        if Rec."Document Type" <> Rec."Document Type"::Order then
            exit;

        PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
        PurchaseLine.SetRange("Document No.", Rec."Document No.");

        PurchaseLine.SetRange("Short Closed", true);
        if not PurchaseLine.IsEmpty() then
            InsertApprovalComment(Rec, ShortClosedCommentLbl);

        PurchaseLine.SetRange("Short Closed"); // Clear this filter before checking Cancelled.
        PurchaseLine.SetRange("Cancelled Line", true);
        if not PurchaseLine.IsEmpty() then
            InsertApprovalComment(Rec, CancelledCommentLbl);
    end;

    local procedure InsertApprovalComment(
        ApprovalEntry: Record "Approval Entry"; CommentText: Text[80])
    var
        ApprovalComment: Record "Approval Comment Line";
    begin
        ApprovalComment.LockTable();
        ApprovalComment.SetRange("Record ID to Approve", ApprovalEntry."Record ID to Approve");
        ApprovalComment.SetRange("Workflow Step Instance ID", ApprovalEntry."Workflow Step Instance ID");
        ApprovalComment.SetRange(Comment, CommentText);
        if not ApprovalComment.IsEmpty() then
            exit;

        ApprovalComment.Reset();
        ApprovalComment.Init();
        ApprovalComment."Entry No." := ApprovalComment.GetLastEntryNo() + 1;
        ApprovalComment."Table ID" := ApprovalEntry."Table ID";
        ApprovalComment."Document Type" := ApprovalEntry."Document Type";
        ApprovalComment."Document No." := ApprovalEntry."Document No.";
        ApprovalComment."Record ID to Approve" := ApprovalEntry."Record ID to Approve";
        ApprovalComment."Workflow Step Instance ID" := ApprovalEntry."Workflow Step Instance ID";
        ApprovalComment."User ID" := ApprovalEntry."Sender ID";
        ApprovalComment."Date and Time" := CurrentDateTime();
        ApprovalComment.Comment := CommentText;
        // ApprovalComment.Insert(true);
        ApprovalComment.Insert();
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnAfterPostPurchaseDoc', '', false, false)]
    local procedure HandleOnAfterPostPurchaseDoc(var PurchaseHeader: Record "Purchase Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; PurchRcpHdrNo: Code[20]; RetShptHdrNo: Code[20]; PurchInvHdrNo: Code[20]; PurchCrMemoHdrNo: Code[20]; CommitIsSupressed: Boolean)
    var
        PurchLine: Record "Purchase Line";
    begin
        if PurchRcpHdrNo = '' then
            exit;

        if PurchaseHeader."Document Type" <> PurchaseHeader."Document Type"::Order then
            exit;

        PurchLine.Reset();
        PurchLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchLine.SetRange("Document No.", PurchaseHeader."No.");
        PurchLine.SetFilter("Total Short Close Qty", '<>0');
        if PurchLine.FindSet() then
            repeat
                PurchLine."Outstanding Quantity" := purchline.Quantity - purchline."Quantity Received" - PurchLine."Total Short Close Qty";
                PurchLine."Outstanding Qty. (Base)" := PurchLine."Outstanding Quantity" * PurchLine."Qty. per Unit of Measure";
                if PurchLine."Outstanding Quantity" < 0 then
                    PurchLine."Outstanding Quantity" := 0;
                PurchLine.Modify();
            until PurchLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch. Post Invoice Events",
    'OnPostLedgerEntryOnBeforeGenJnlPostLine', '', false, false)]
    local procedure SetVendorLedgerJIMSDueDate(
    var GenJnlLine: Record "Gen. Journal Line";
    var PurchHeader: Record "Purchase Header")
    begin
        if PurchHeader."Document Type" <> PurchHeader."Document Type"::Invoice then
            exit;

        if PurchHeader."JIMS Due Date" = 0D then
            exit;

        GenJnlLine."Due Date" := PurchHeader."JIMS Due Date";
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostSalesDoc', '', false, false)]
    local procedure CheckPharmacyAmountOnSalesCreditMemo(var SalesHeader: Record "Sales Header")
    var
        CalcStatistics: Codeunit "Calculate Statistics";
        AmountToCustomer: Decimal;
    begin
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::"Credit Memo" then
            exit;

        if not SalesHeader."Pharmacy Integration" then
            exit;

        CalcStatistics.GetSalesStatisticsAmount(
            SalesHeader, AmountToCustomer);

        if Abs(Abs(SalesHeader."Pharmacy Amount") - Abs(AmountToCustomer)) > 1.10 then
            Error(
                'Difference between Pharmacy Amount and Sales Credit Memo Statistics Net Amount cannot be more than 1.');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reference Invoice No. Mgt.", 'OnBeforeCheckRefInvoiceNoSalesHeader', '', false, false)]
    local procedure SkipSalesCreditMemoReferenceCheck(var SalesHeader: Record "Sales Header"; var IsHandled: Boolean)
    var
        SalesSetup: Record "Sales & Receivables Setup";
    begin
        if IsHandled or (SalesHeader."Document Type" <> SalesHeader."Document Type"::"Credit Memo") then
            exit;

        if SalesSetup.Get() then
            IsHandled := SalesSetup."Skip Cr. Memo Ref. Inv. Check";
    end;
}