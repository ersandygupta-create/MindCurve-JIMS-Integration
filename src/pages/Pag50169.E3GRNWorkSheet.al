page 50169 "E3 GRN Work Sheet"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "E3 GRN Work Sheet";
    Caption = 'GRN Work Sheet';

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("PO No."; Rec."PO No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase order number.';
                    Editable = false;
                }
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line number.';
                    Editable = false;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item number.';
                    Editable = false;
                }
                field("Item Name"; Rec."Item Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the item name.';
                }
                field("PO Qty"; Rec."PO Qty")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the purchase order quantity.';
                }
                field("Free Qty"; Rec."Free Qty")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase Free quantity.';
                }
                field("Outstanding Qty"; Rec."Outstanding Qty")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the outstanding quantity.';
                }
                field("Invoice Qty"; Rec."Invoice Qty")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the invoice quantity.';
                    ShowMandatory = true;
                }
                field("Receipt Qty"; Rec."Receipt Qty")
                {
                    ApplicationArea = All;
                    Caption = 'Qty. to Receive';
                    ToolTip = 'Specifies the receipt quantity.';
                    ShowMandatory = true;
                }
                field("Quantity Received"; Rec."Quantity Received")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Shortage Qty"; Rec."Shortage Qty")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies a value Shortage Qty';
                }
                field("Rejected Qty"; Rec."Rejected Qty")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the rejected quantity.';
                    ShowMandatory = true;
                }
                field("Net Qty Received"; Rec."Net Qty Received")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the final Net Qty Received';
                }
                field("Lot No."; Rec."Lot No.")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the lot number.';
                    trigger OnAssistEdit()
                    var
                        PurchSetup: Record "Purchases & Payables Setup";
                        NoSeries: Codeunit "No. Series";
                    begin
                        PurchSetup.Get();
                        PurchSetup.TestField("Lot Nos.");

                        if Rec."Lot No." = '' then begin
                            Rec."No. Series" := PurchSetup."Lot Nos.";
                            Rec."Lot No." := NoSeries.GetNextNo(Rec."No. Series", WorkDate(), true);
                            CurrPage.Update();
                        end;
                    end;
                }
                field("Mfg Date"; Rec."Manufacturing Date")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the manufacturing date.';
                    trigger OnValidate()
                    begin
                        if Rec."Manufacturing Date" > WorkDate() then
                            Error(
                                'Manufacturing Date cannot be greater than Work Date %1.',
                                WorkDate());
                    end;
                }
                field("Exp. Date"; Rec."Expiry Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the expiry date.';
                    Editable = true;
                    ShowMandatory = true;

                    trigger OnValidate()
                    var
                        PurchPaySetup: Record "Purchases & Payables Setup";
                        AllowedExpiryFormula: DateFormula;
                        MinimumExpiryDate: Date;
                    begin
                        if Rec."Expiry Date" = 0D then
                            exit;

                        PurchPaySetup.Get();

                        if PurchPaySetup."Allowed Expiry Date" = '' then
                            exit;

                        if not Evaluate(
                            AllowedExpiryFormula,
                            PurchPaySetup."Allowed Expiry Date")
                        then
                            Error(
                                'Invalid Allowed Expiry Date formula %1 in Purchases & Payables Setup. Example: 90D.',
                                PurchPaySetup."Allowed Expiry Date");

                        // Replace "GRN Date" with your actual GRN Worksheet Date field
                        MinimumExpiryDate :=
                            CalcDate(AllowedExpiryFormula, Rec."GRN Date");

                        if Rec."Expiry Date" < MinimumExpiryDate then
                            Error(
                                'Expiry Date cannot be earlier than %1. Allowed expiry period is %2 from the GRN Date %3.',
                                MinimumExpiryDate,
                                PurchPaySetup."Allowed Expiry Date",
                                Rec."GRN Date");
                    end;
                }
                field("Unit of Measure"; Rec."Unit of Measure")
                {
                    ApplicationArea = All;
                }
                field("Qty. per Unit of Measure"; Rec."Qty. per Unit of Measure")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a value Qty. per Unit of Measure';
                }
                field("Indent Doc ID"; Rec."Indent Doc ID")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the indent number.';
                }
                field("Indent Line No."; Rec."Indent Line No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the indent line number.';
                }
                field("Department Code"; Rec."Department Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the department code.';
                }
                field("Department Name"; Rec."Department Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the department name.';
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the SKU unit of measure (UOM).';
                }
                field("HSN Code"; Rec."HSN Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the HSN code.';
                }
                field("Indent SKU Qty"; Rec."Indent SKU Qty")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the requested quantity from the indent.';
                }
                field("Item GST Nature"; Rec."Item GST Nature")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the GST nature of the item.';
                }
                field("Supplier Batch No."; Rec."Supplier Batch No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the supplier batch number.';
                    ShowMandatory = true;
                }
                field("Line Gross"; Rec."Line Gross")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the gross amount for the line.';
                }
                field(MRP; Rec.MRP)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum retail price.';
                    ShowMandatory = true;
                    trigger OnValidate()
                    begin
                        if (Rec."PO MRP" <> 0) and (Rec.MRP < Rec."PO MRP") then
                            Error(
                                'MRP cannot be less than PO MRP. MRP must be greater than or equal to PO MRP. PO MRP: %1.',
                                Rec."PO MRP");
                    end;
                }
                field("PO MRP"; Rec."PO MRP")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the maximum retail PO MRP.';
                }
                field(Scheme; Rec.Scheme)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the maximum retail Scheme.';
                }
                field(skuMrp; Rec."SKU MRP")
                {
                    ApplicationArea = All;
                    Caption = 'SKU MRP';
                    ToolTip = 'Specifies the SKU MRP.';
                }
                field(saleRate; Rec."Sale Rate")
                {
                    ApplicationArea = All;
                    Caption = 'Sale Rate';
                    ShowMandatory = true;
                    ToolTip = 'Specifies the sale rate.';

                }
                field(skuSaleRate; Rec."SKU Sale Rate")
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                    Caption = 'SKU Sale Rate';
                    ToolTip = 'Specifies the SKU sale rate.';
                }
                field(staffSaleRate; Rec."Staff Sale Rate")
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                    Caption = 'Staff Sale Rate';
                    ToolTip = 'Specifies the staff sale rate.';
                }
                field(skuStaffSaleRate; Rec."SKU Staff Sale Rate")
                {
                    ApplicationArea = All;
                    Caption = 'SKU Staff Sale Rate';
                    ToolTip = 'Specifies the SKU staff sale rate.';
                }
                field("OH Amt Net"; Rec."OH Amt Net")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the line net amount.';
                }
                field("Landed SKU Value"; Rec."Landed SKU Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line landed SKU value.';
                }
                field("Landed SKU Rate"; Rec."Landed SKU Rate")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line landed SKU rate.';
                }
                field(Remark; Rec.Remark)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line remark.';
                }
                field(Rate; Rec.Rate)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the purchase rate.';
                }
                field("Item Make Name"; Rec."Item Make Name")
                {
                    ApplicationArea = All;
                    Caption = 'Item Make Name';
                    Editable = false;
                    ToolTip = 'Specifies the name of the item make.';
                }
                field(itemMakeCode; Rec."Item Make Code")
                {
                    ApplicationArea = All;
                    Caption = 'Item Make Code';
                    Editable = false;
                    ToolTip = 'Specifies the item make code.';
                }
                field(gstTypeCode; Rec."GST Type Code")
                {
                    ApplicationArea = All;
                    Caption = 'GST Type Code';
                    ToolTip = 'Specifies the GST type code.';
                }
                field("Line Discount Amount"; Rec."Line Discount Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line discount amount.';
                    Editable = false;
                }
                field("Line Discount Percentage"; Rec."Line Discount Percentage")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the line discount percentage.';
                }
                field("Taxable Amount"; Rec."Taxable Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the taxable amount.';
                }
                field("GST group Code"; Rec."GST group Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the GST group code.';
                }
                field("GST Jurisdiction Type"; Rec."GST Jurisdiction Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the GST Jurisdiction Type.';
                }
                field("CGST %"; Rec."CGST %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the CGST percentage.';
                }
                field("CGST Amount"; Rec."CGST Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the CGST amount.';
                }
                field("SGST %"; Rec."SGST %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the SGST percentage.';
                }
                field("SGST Amount"; Rec."SGST Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the SGST amount.';
                }
                field("IGST %"; Rec."IGST %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the IGST percentage.';
                }
                field("IGST Amount"; Rec."IGST Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the IGST amount.';
                }
                field("Final Discount %"; Rec."Final Discount %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the final discount percentage.';
                }
                field("Final Discount Amount"; Rec."Final Discount Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the final discount amount.';
                }
                field("Rec SKU QTY"; Rec."Rec SKU QTY")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the received SKU quantity.';
                }
                field("UGST %"; Rec."UGST %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the UGST percentage.';
                }
                field("UGST Amount"; Rec."UGST Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the UGST amount.';
                }
                field("GRN Date"; Rec."GRN Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the GRN date.';
                }
                field("Challan No."; Rec."Challan No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the challan number.';
                }
                field("Challan Date"; Rec."Challan Date")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the challan date.';
                }
                field("Challan Qty"; Rec."Challan Qty")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the challan quantity.';
                }
                field("Accepted Qty"; Rec."Accepted Qty")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the accepted quantity.';
                }
                field("Supplier State"; Rec."Supplier State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the supplier state.';
                }
                field("V Prefix"; Rec."V Prefix")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher prefix.';
                }
                field("Voucher Type"; Rec."Voucher Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher type.';
                }
                field("Vendor Code"; Rec."Vendor Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the vendor code.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a value Shortcut Dimension 1 Code.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Receive")
            {
                ApplicationArea = All;
                Caption = 'Receive';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    GRNWorksheet: Record "E3 GRN Work Sheet";

                    PurchHeader: Record "Purchase Header";
                    PurchLine: Record "Purchase Line";
                    PurchRcptHeader: Record "Purch. Rcpt. Header";
                    PurchRcptLine: Record "Purch. Rcpt. Line";
                    SelectedGRNWorksheet: Record "E3 GRN Work Sheet";
                    TempPostedSelectedGRNWorksheet: Record "E3 GRN Work Sheet" temporary;
                    GRNToReceive: Record "E3 GRN Work Sheet";
                    TempConsolidateLine: record "E3 GRN Work Sheet" temporary;
                    postReceipt: Boolean;
                    worksheetpage: page "E3 GRN Work Sheet List";
                    GRNWorkSheetRec: Record "E3 GRN Work Sheet Header";
                    ConsolidateLine: Record "E3 GRN Work Sheet";
                    PrevLine: Integer;
                    POList: Record "Purchase Header";
                    PostedReceiptNo: Text[30];
                    LastReceiptNo: Code[20];
                    POListNo: Code[20];
                    PostedGRNHeader: Record "E3 GRN Work Sheet Header";
                    DeleteGRNWorksheet: Record "E3 GRN Work Sheet";
                    ExistingPurchRcptHeader: Record "Purch. Rcpt. Header";
                    CheckMRPConfirmLbl: Label 'Kindly check MRP in GRN Work Sheet. Do you want to continue receiving?';
                begin

                    CurrPage.SaveRecord();
                    // Validate the whole PO before confirmation or receipt processing.
                    GRNWorksheet.Reset();
                    GRNWorksheet.SetRange("PO No.", Rec."PO No.");
                    if GRNWorksheet.FindSet() then
                        repeat
                            if GRNWorksheet."Sale Rate" > GRNWorksheet.MRP then
                                Error(
                                    'Cannot receive PO %1, line %2. Sale Rate (%3) cannot exceed MRP (%4).',
                                    GRNWorksheet."PO No.",
                                    GRNWorksheet."Line No.",
                                    GRNWorksheet."Sale Rate",
                                    GRNWorksheet.MRP);
                        until GRNWorksheet.Next() = 0;

                    if not Confirm(CheckMRPConfirmLbl, false) then
                        exit;

                    purchHeader.get(purchHeader."Document Type"::Order, Rec."PO No.");
                    purchheader.TestStatusIsNotReleased();
                    ExistingPurchRcptHeader.Reset();
                    ExistingPurchRcptHeader.SetRange(
                        "Buy-from Vendor No.",
                        purchHeader."Buy-from Vendor No.");
                    ExistingPurchRcptHeader.SetRange(
                        "Vendor Invoice No.",
                        purchHeader."Vendor Invoice No.");

                    if ExistingPurchRcptHeader.FindFirst() then
                        Error(
                            'Vendor Invoice No. %1 already exists for Vendor %2 in Purchase Receipt %3.',
                            purchHeader."Vendor Invoice No.",
                            purchHeader."Buy-from Vendor No.",
                            ExistingPurchRcptHeader."No.");
                    CurrPage.SetSelectionFilter(SelectedGRNWorksheet);

                    if SelectedGRNWorksheet.IsEmpty() then
                        Error('Please select at least one GRN Worksheet line.');
                    if SelectedGRNWorksheet.FindFirst() then;
                    //GRNWorksheet := SelectedGRNWorksheet;
                    GRNToReceive.Reset();
                    GRNToReceive.SetRange("PO No.", SelectedGRNWorksheet."PO No.");
                    // GRNToReceive.SetFilter("Receipt Created", '%1', false);
                    GRNToReceive.SetFilter("Lot Assigned", '%1', true);
                    GRNToReceive.SetCurrentKey("PO No.", "Orig. Line No.");

                    if GRNToReceive.FindSet() then
                        repeat
                            // if GRNToReceive."Receipt Qty" > 0 then begin

                            if not PurchHeader.Get(
                                PurchHeader."Document Type"::Order,
                                SelectedGRNWorksheet."PO No.")
                            then
                                Error(
                                    'Purchase Order %1 does not exist.',
                                    SelectedGRNWorksheet."PO No.");

                            if PurchHeader."Vendor Invoice No." = '' then
                                Error('Vendor Invoice No. cannot be blank for Purchase Order %1.', PurchHeader."No.");

                            ConsolidateLine.Reset();
                            //   ConsolidateLine.SetCurrentKey("PO Qty", "Line No.", "Orig. Line No.");
                            ConsolidateLine.SetRange("PO No.", GRNToReceive."PO No.");
                            ConsolidateLine.SetRange("Orig. Line No.", GRNToReceive."Orig. Line No.");
                            ConsolidateLine.SetFilter("Lot Assigned", '%1', True);
                            // ConsolidateLine.SetFilter("Receipt Created", '%1', false);
                            ConsolidateLine.CalcSums("Receipt Qty");



                            if (PrevLine <> GRNToReceive."Orig. Line No.") then
                                if PurchLine.Get(PurchHeader."Document Type", PurchHeader."No.", GRNToReceive."Orig. Line No.") then begin
                                    PurchLine."Qty. to Receive" := SelectedGRNWorksheet."Receipt Qty";
                                    PurchLine.Validate("Qty. to Receive", ConsolidateLine."Receipt Qty");
                                    PurchLine.Modify(true);
                                    if ConsolidateLine."Receipt Qty" > 0 then begin
                                        GRNToReceive."Receipt Created" := true;
                                        GRNToReceive."Quantity Received" := GRNToReceive."Receipt Qty";
                                        GRNToReceive.Modify();

                                    end;
                                end;
                            PrevLine := GRNToReceive."Orig. Line No.";
                            // end;
                            if GRNToReceive."Receipt Qty" > 0 then begin
                                TempPostedSelectedGRNWorksheet := GRNToReceive;
                                TempPostedSelectedGRNWorksheet.Insert();

                            end;
                            // TempConsolidateLine := GRNToReceive;
                            // if not TempConsolidateLine.Insert() then
                            //     TempConsolidateLine.Modify();
                            TempConsolidateLine.Init();
                            TempConsolidateLine."PO No." := GRNToReceive."PO No.";
                            TempConsolidateLine."Line No." := GRNToReceive."Line No.";
                            TempConsolidateLine."Orig. Line No." := GRNToReceive."Orig. Line No.";
                            TempConsolidateLine.Insert();
                            postReceipt := true;
                        until GRNToReceive.Next() = 0;
                    if postReceipt then begin
                        POList.Reset();
                        POList.SetRange("Document Type", POList."Document Type"::Order);

                        if TempPostedSelectedGRNWorksheet.FindSet() then
                            repeat
                                if POListNo <> TempPostedSelectedGRNWorksheet."PO No." then begin
                                    POListNo := TempPostedSelectedGRNWorksheet."PO No.";
                                    if POList.Get(POList."Document Type"::Order, TempPostedSelectedGRNWorksheet."PO No.")
                                    then begin

                                        POList.Receive := true;
                                        POList.Invoice := false;

                                        Codeunit.Run(Codeunit::"Purch.-Post", POList);
                                        PostedReceiptNo := POList."Last Receiving No.";

                                    end;
                                end;
                            //  SelectedGRNWorksheet.Delete(false)
                            until TempPostedSelectedGRNWorksheet.Next() = 0;

                    end;

                    CopyPostedReceiptToGRN(TempPostedSelectedGRNWorksheet);
                    if TempConsolidateLine.FindSet() then
                        repeat
                            // Use .Get() with your primary key fields ("PO No.", "Line No.", etc.) 
                            // to fetch and delete the real record safely
                            if GRNToReceive.Get(TempConsolidateLine."PO No.", TempConsolidateLine."Line No.", TempConsolidateLine."Orig. Line No.") then
                                GRNToReceive.Delete(true); // Pass 'true' to trigger any deletion logic/triggers
                        until TempConsolidateLine.Next() = 0;
                    //deletePostedGrnWorksheet(TempPostedSelectedGRNWorksheet."PO No.");
                    CurrPage.Update(false);

                    if Confirm('Purchase Receipt %1 posted successfully and GRN data has been created. Do you want to open the E3 GRN Work Sheet List?',
                                true, PostedReceiptNo) then
                        // Page.Run(Page::"E3 GRN Work Sheet List");
                        begin


                        GRNWorkSheetRec.Reset();
                        GRNWorkSheetRec.SetRange("Document ID", PostedReceiptNo);
                        worksheetpage.SetTableView(GRNWorkSheetRec);
                        worksheetpage.Run();
                    end;
                end;
            }
            action(Split)
            {
                Caption = 'Split';
                ApplicationArea = All;
                Image = Split;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Splits the selected GRN worksheet line into a new line.';

                trigger OnAction()
                var
                    SplitQtyPage: Page "E3 Split Qty";
                    SplitQty: Decimal;
                begin
                    // Open Split Quantity dialog
                    if SplitQtyPage.RunModal() <> Action::OK then
                        exit;

                    SplitQty := SplitQtyPage.GetSplitQty();

                    if SplitQty <= 0 then
                        exit;

                    // Split selected line
                    Rec.SplitGRNLine(Rec, SplitQty);

                    CurrPage.Update(false);
                end;
            }
            action("Assign Lot No.")
            {
                Caption = 'Assign Lot No.';
                Image = ItemTrackingLines;
                ApplicationArea = All;
                Visible = false;
                ToolTip = 'Assigns the Lot No. and Expiry Date from the GRN Work Sheet to the related Purchase Line item tracking.';

                trigger OnAction()
                begin
                    // Rec.AssignLotNoToPurchaseLine();
                    Rec.CreateItemTrackingForPurchLine();

                    Message(
                        'Lot No. %1 assigned successfully to Purchase Order %2, Line %3.',
                        Rec."Lot No.",
                        Rec."PO No.",
                        Rec."Line No.");
                end;
            }
            action("Assign Batch No.")
            {
                Caption = 'Assign Batch No.';
                Image = ItemTrackingLines;
                ApplicationArea = All;
                Visible = true;
                ToolTip = 'Assigns all Supplier Batch Nos., Lot Nos. and Expiry Dates from the GRN Work Sheet to the related Purchase Line item tracking.';

                trigger OnAction()
                var
                    SelectedGRNLine: Record "E3 GRN Work Sheet";
                    SelectedCount: Integer;
                    SkippedCount: Integer;
                begin
                    CurrPage.SetSelectionFilter(SelectedGRNLine);

                    if SelectedGRNLine.FindSet() then
                        repeat
                            // Do not create Lot Information if Receipt Qty is 0
                            if SelectedGRNLine."Receipt Qty" = 0 then begin
                                SkippedCount += 1;
                                continue;
                            end;
                            if SelectedGRNLine."Lot Assigned" = true then begin
                                SkippedCount += 1;
                                continue;
                            end;
                            ValidateInvoiceQtyForOrigLine(SelectedGRNLine);

                            SelectedGRNLine.CreateItemTrackingForPurchLine();
                            SelectedCount += 1;
                        until SelectedGRNLine.Next() = 0;

                    if SkippedCount > 0 then
                        Message(
                            '%1 GRN line(s) processed successfully.\%2 GRN line(s) skipped because Receipt Qty is 0 or Lot alreadt assigned.',
                            SelectedCount,
                            SkippedCount)
                    else
                        Message('%1 GRN line(s) processed successfully.', SelectedCount);
                end;
            }

        }
    }
    local procedure deletePostedGrnWorksheet(PO_No: Code[20])
    var
        GRNWorksheet: Record "E3 GRN Work Sheet";
    begin
        grnworksheet.SetRange("PO No.", PO_No);
        GRNWorksheet.SetFilter("Receipt Created", '%1', true);
        GRNWorksheet.DeleteAll(false);

    end;

    local procedure CopyPostedReceiptToGRN(var SelectedGRNWorksheet: Record "E3 GRN Work Sheet")
    var
        PurchRcptHeader: Record "Purch. Rcpt. Header";
        PurchRcptLine: Record "Purch. Rcpt. Line";
        GRNHeader: Record "E3 GRN Work Sheet Header";
        GRNLine: Record "E3 GRN Work Sheet Line";
        POHeader: Record "Purchase Header";
        GRNWorksheet: Record "E3 GRN Work Sheet";
        NewDocumentID: Code[20];
        LineNo: Integer;
        GeneralLedgerSetup: Record "General Ledger Setup";
        DimensionValue: Record "Dimension Value";
        Location: Record Location;
    begin
        LineNo := 10000;
        if SelectedGRNWorksheet.FindSet() then
            repeat
                if not POHeader.Get(
                    POHeader."Document Type"::Order, SelectedGRNWorksheet."PO No.")
                then
                    continue;

                PurchRcptHeader.Reset();
                PurchRcptHeader.SetRange("Order No.", SelectedGRNWorksheet."PO No.");
                if PurchRcptHeader.FindLast() then begin

                    NewDocumentID := PurchRcptHeader."No.";


                    // Check Purchase Challan already exists
                    // if POHeader."Vendor Invoice No." <> '' then begin
                    //     GRNHeader.Reset();
                    //     GRNHeader.SetRange("Purchase Challan No.", POHeader."Vendor Invoice No.");
                    //     if GRNHeader.FindFirst() then
                    //         Error('Purchase Challan No. %1 already exists in GRN %2. Cannot create duplicate GRN.',
                    //             POHeader."Vendor Invoice No.",
                    //             GRNHeader."Document ID");
                    // end;

                    // Create GRN Header
                    if not GRNHeader.Get(NewDocumentID) then begin
                        GRNHeader.Init();
                        GRNHeader."Document ID" := NewDocumentID;
                        GRNHeader."Voucher Date" := PurchRcptHeader."Posting Date";
                        GRNHeader."Supplier Code" := PurchRcptHeader."Buy-from Vendor No.";
                        GRNHeader."Purchase Challan No." := POHeader."Vendor Invoice No.";
                        GRNHeader."Department Code" := PurchRcptHeader."Location Code";
                        GRNHeader."Department Name" := PurchRcptHeader."Ship-to Name";
                        GRNHeader."Place of Supply" := PurchRcptHeader."Location State Code";
                        GRNHeader."Purchase Challan Date" := PurchRcptHeader."Document Date";
                        GRNHeader."Business Unit Code" := PurchRcptHeader."Shortcut Dimension 1 Code";
                        GRNHeader.Sync := PurchRcptHeader.Sync;
                        GeneralLedgerSetup.Get();

                        if GRNHeader."Business Unit Code" <> '' then begin
                            DimensionValue.Reset();
                            DimensionValue.SetRange("Dimension Code", GeneralLedgerSetup."Global Dimension 1 Code");
                            DimensionValue.SetRange(Code, GRNHeader."Business Unit Code");

                            if DimensionValue.FindFirst() then
                                GRNHeader."Business Unit Name" := DimensionValue.Name
                            else
                                GRNHeader."Business Unit Name" := '';
                        end else
                            GRNHeader."Business Unit Name" := '';

                        GRNHeader."Party Type" := Format(PurchRcptHeader."GST Vendor Type");
                        GRNHeader.GSTIN := PurchRcptHeader."Vendor GST Reg. No.";
                        GRNHeader."E-Way Bill No." := PurchRcptHeader."Order No.";
                        GRNHeader."E-Way Bill Date" := PurchRcptHeader."Bill of Entry Date";
                        //GRNHeader."GST Location" := PurchRcptHeader."Location GST Reg. No.";
                        GRNHeader."RCM Applicable" := PurchRcptHeader."RCM Exempt";
                        GRNHeader."Legal Entity" := GRNHeader."Business Unit Name";
                        GRNHeader."Prepared By" := CopyStr(UserId(), 1, MaxStrLen(GRNHeader."Prepared By"));
                        GRNHeader."Prepared Date" := CurrentDateTime();
                        GRNHeader."Approved By" := CopyStr(UserId(), 1, MaxStrLen(GRNHeader."Approved By"));
                        GRNHeader."Approval Date Time" := CurrentDateTime();
                        GRNHeader.Status := 'Posted';
                        GRNHeader."Voucher Type" := SelectedGRNWorksheet."Voucher Type";
                        GRNHeader.Prefix := SelectedGRNWorksheet."V Prefix";
                        GRNHeader."GST Location" := Format(SelectedGRNWorksheet."GST Jurisdiction Type");
                        //GRNHeader."OH Final Discount %" := SelectedGRNWorksheet."Final Discount %";
                        //GRNHeader."OH Final Discount Amount" := SelectedGRNWorksheet."Final Discount Amount";
                        GRNHeader.Insert(true);
                    end;
                    // Find posted receipt lines
                    PurchRcptLine.Reset();
                    PurchRcptLine.SetRange("Document No.", PurchRcptHeader."No.");
                    PurchRcptLine.SetRange("Order Line No.", SelectedGRNWorksheet."Line No.");
                    if PurchRcptLine.FindFirst() then;
                    // if PurchRcptLine.Type = PurchRcptLine.Type::Item then begin
                    Clear(GRNWorksheet);

                    // if not GRNWorksheet.Get(SelectedGRNWorksheet."PO No.", SelectedGRNWorksheet."Line No.", SelectedGRNWorksheet."Orig. Line No.")
                    // then begin
                    //     LineNo += 10000;
                    //     continue;
                    // end;

                    //Prevent duplicate GRN lines

                    GRNLine.Reset();
                    GRNLine.SetRange("Document ID", NewDocumentID);
                    GRNLine.SetRange("Line No.", LineNo);

                    if not GRNLine.FindFirst() then begin

                        GRNLine.Init();
                        GRNLine."Document ID" := NewDocumentID;
                        GRNLine."Line No." := LineNo;
                        GRNLine."Indent Document ID" := PurchRcptLine."Indent No.";
                        GRNLine."Indent Line No." := PurchRcptLine."Indent Line No.";
                        GRNLine."Item Code" := SelectedGRNWorksheet."Item No.";
                        GRNLine."Item Name" := SelectedGRNWorksheet."Item Name";
                        GRNLine."Department Code" := PurchRcptLine."Location Code";
                        if Location.Get(PurchRcptLine."Location Code") then
                            GRNLine."Department Name" := Location.Name
                        else
                            GRNLine."Department Name" := '';
                        GRNLine."Unit Code" := SelectedGRNWorksheet."Unit of Measure";
                        GRNLine."Received SKU Qty" := PurchRcptLine.Quantity;
                        GRNLine."Rec SKU QTY" := SelectedGRNWorksheet."Rec SKU QTY";
                        GRNLine."Indent SKU Qty" := SelectedGRNWorksheet."Indent SKU Qty";
                        GRNLine."Received SKU Qty" := SelectedGRNWorksheet."Receipt Qty";
                        GRNLine.Rate := SelectedGRNWorksheet.Rate;
                        GRNLine."Gross Amount" := SelectedGRNWorksheet."Line Gross";
                        GRNLine."Discount Amount" := SelectedGRNWorksheet."Line Discount Amount";
                        GRNLine."Discount %" := SelectedGRNWorksheet."Line Discount Percentage";
                        GRNLine."Taxable Amount" := SelectedGRNWorksheet."Taxable Amount";
                        GRNLine."CGST %" := SelectedGRNWorksheet."CGST %";
                        GRNLine."CGST Amount" := SelectedGRNWorksheet."CGST Amount";
                        GRNLine."SGST %" := SelectedGRNWorksheet."SGST %";
                        GRNLine."SGST Amount" := SelectedGRNWorksheet."SGST Amount";
                        GRNLine."IGST %" := SelectedGRNWorksheet."IGST %";
                        GRNLine."IGST Amount" := SelectedGRNWorksheet."IGST Amount";
                        GRNLine."UGST %" := SelectedGRNWorksheet."UGST %";
                        GRNLine."UGST Amount" := SelectedGRNWorksheet."UGST Amount";
                        GRNLine."Final Discount %" := SelectedGRNWorksheet."Final Discount %";
                        GRNLine."Final Discount Amount" := SelectedGRNWorksheet."Final Discount Amount";
                        GRNLine."Net Amount" := SelectedGRNWorksheet."OH Amt Net";
                        GRNLine."Landed SKU Value" := SelectedGRNWorksheet."Landed SKU Value";
                        GRNLine."Landed SKU Rate" := SelectedGRNWorksheet."Landed SKU Rate";
                        GRNLine.Remark := SelectedGRNWorksheet.Remark;
                        GRNLine.MRP := SelectedGRNWorksheet.MRP;
                        GRNLine."SKU MRP" := SelectedGRNWorksheet."SKU MRP";
                        GRNLine."Sale Rate" := SelectedGRNWorksheet."Sale Rate";
                        GRNLine."SKU Sale Rate" := SelectedGRNWorksheet."SKU Sale Rate";
                        GRNLine."Staff Sale Rate" := SelectedGRNWorksheet."Staff Sale Rate";
                        GRNLine."SKU Staff Sale Rate" := SelectedGRNWorksheet."SKU Staff Sale Rate";
                        GRNLine.Barcode := SelectedGRNWorksheet."Supplier Batch No.";
                        GRNLine."Batch No." := SelectedGRNWorksheet."Supplier Batch No.";
                        GRNLine."Manufacturing Date" := SelectedGRNWorksheet."Manufacturing Date";
                        GRNLine."Expiry Date" := SelectedGRNWorksheet."Expiry Date";
                        GRNLine."Item Make Code" := SelectedGRNWorksheet."Item Make Code";
                        GRNLine."GST Type Code" := SelectedGRNWorksheet."GST Type Code";
                        GRNLine."Item GST Nature" := Format(SelectedGRNWorksheet."Item GST Nature");
                        GRNLine."HSN Code" := SelectedGRNWorksheet."HSN Code";

                        GRNLine.Status := 'Posted';

                        GRNLine.Insert(true);
                    end;

                end;


                // end;
                LineNo += 10000;
                UpdateGRNHeaderAmounts(NewDocumentID);

            until SelectedGRNWorksheet.Next() = 0;
    end;

    local procedure UpdateGRNHeaderAmounts(DocumentID: Code[20])
    var
        GRNHeader: Record "E3 GRN Work Sheet Header";
        GRNLine: Record "E3 GRN Work Sheet Line";
    begin
        if not GRNHeader.Get(DocumentID) then
            exit;

        // Reset Header Amounts
        GRNHeader."OH Amount Gross" := 0;
        GRNHeader."OH Amount Discount" := 0;
        GRNHeader."OH Amount Taxable" := 0;
        GRNHeader."OH Amount CGST" := 0;
        GRNHeader."OH Amount SGST" := 0;
        GRNHeader."OH Amount IGST" := 0;
        GRNHeader."OH Amount UGST" := 0;
        GRNHeader."OH Amount Total" := 0;
        GRNHeader."OH Final Discount Amount" := 0;
        GRNHeader."OH Net Amount" := 0;
        GRNHeader."OH Landed Value" := 0;

        GRNLine.Reset();
        GRNLine.SetRange("Document ID", DocumentID);
        GRNLine.SetFilter("Received SKU Qty", '>%1', 0);

        if GRNLine.FindSet() then
            repeat
                GRNHeader."OH Amount Gross" += GRNLine."Gross Amount";
                GRNHeader."OH Amount Discount" += GRNLine."Discount Amount";
                GRNHeader."OH Amount Taxable" += GRNLine."Taxable Amount";
                GRNHeader."OH Amount CGST" += GRNLine."CGST Amount";
                GRNHeader."OH Amount SGST" += GRNLine."SGST Amount";
                GRNHeader."OH Amount IGST" += GRNLine."IGST Amount";
                GRNHeader."OH Amount UGST" += GRNLine."UGST Amount";
                GRNHeader."OH Final Discount Amount" += GRNLine."Final Discount Amount";
                GRNHeader."OH Amount Total" += GRNLine."Taxable Amount" + GRNLine."CGST Amount" + GRNLine."SGST Amount" + GRNLine."IGST Amount" + GRNLine."UGST Amount";
                GRNHeader."OH Net Amount" += GRNLine."Net Amount";
                GRNHeader."OH Landed Value" += GRNLine."Landed SKU Value";

            until GRNLine.Next() = 0;

        GRNHeader.Modify(true);
    end;

    local procedure ValidateInvoiceQtyForOrigLine(GRNLine: Record "E3 GRN Work Sheet")
    var
        PurchLine: Record "Purchase Line";
        SplitGRNLine: Record "E3 GRN Work Sheet";
        OrigLineNo: Integer;
        TotalInvoiceQty: Decimal;
    begin
        if GRNLine."Invoice Qty" <= 0 then
            Error(
                'Invoice Qty must be greater than zero for PO %1, Line %2.',
                GRNLine."PO No.",
                GRNLine."Line No.");

        SplitGRNLine.Reset();
        SplitGRNLine.SetRange("PO No.", GRNLine."PO No.");

        if GRNLine."Orig. Line No." <> 0 then begin
            OrigLineNo := GRNLine."Orig. Line No.";
            SplitGRNLine.SetRange("Orig. Line No.", OrigLineNo);
        end else begin
            OrigLineNo := GRNLine."Line No.";
            SplitGRNLine.SetRange("Line No.", OrigLineNo);
        end;

        if not PurchLine.Get(PurchLine."Document Type"::Order, GRNLine."PO No.", OrigLineNo) then
            Error(
                'Purchase Order %1, Original Line %2 was not found.',
                GRNLine."PO No.",
                OrigLineNo);

        SplitGRNLine.CalcSums("Invoice Qty");
        TotalInvoiceQty := SplitGRNLine."Invoice Qty";

        // Use PurchLine."Outstanding Quantity" instead of PurchLine.Quantity if partial receipts were already posted
        if TotalInvoiceQty > PurchLine.Quantity - PurchLine."Quantity Received" - PurchLine."Total Short Close Qty" then
            Error(
                'Total Invoice Qty (%1) across split lines cannot exceed Purchase Line Remaining Quantity (%2) for PO %3, Original Line %4.',
                TotalInvoiceQty,
                PurchLine.Quantity,
                GRNLine."PO No.",
                OrigLineNo);
    end;


}