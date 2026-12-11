pageextension 50050 "E3 HIS Purch. Order Subform" extends "Purchase Order Subform"
{

    layout
    {
        modify("Direct Unit Cost")
        {
            Editable = CanEdit;
            trigger OnAfterValidate()
            begin
                if Rec."FOC" then
                    Rec."Direct Unit Cost" := 0;
            end;
        }
        modify("No.")
        {
            Editable = CanEdit;
            trigger OnLookup(var Text: Text): Boolean
            var
                ItemRec: Record Item;
                PurchaseHeader: Record "Purchase Header";
            begin
                if Rec.Type <> Rec.Type::Item then
                    exit(false);

                if not PurchaseHeader.Get(
                    PurchaseHeader."Document Type"::Order,
                    Rec."Document No.")
                then
                    exit(false);

                ItemRec.Reset();
                ItemRec.SetRange("Item Type", PurchaseHeader."Item Type");

                if Page.RunModal(Page::"Item List", ItemRec) = Action::LookupOK then
                    Text := ItemRec."No.";

                exit(true);
            end;
        }
        modify(Description)
        {
            Editable = false;
        }

        modify(Quantity)
        {
            Editable = CanEdit;
        }
        modify("Gen. Prod. Posting Group")
        {
            Editable = CanEdit;
        }
        modify("Location Code")
        {
            Editable = CanEdit;
        }
        modify("Unit of Measure Code")
        {
            Editable = CanEdit;
        }
        modify("Line Amount")
        {
            Editable = CanEdit;
        }
        modify("Line Discount %")
        {
            Editable = CanEdit;
        }
        modify("Line Discount Amount")
        {
            Editable = CanEdit;
        }
        modify("GST Assessable Value")
        {
            Editable = CanEdit;
        }
        modify("Custom Duty Amount")
        {
            Editable = CanEdit;
        }
        modify("GST Group Code")
        {
            Editable = CanEdit;
        }
        modify("HSN/SAC Code")
        {
            Editable = CanEdit;
        }
        modify(FOC)
        {
            Editable = CanEdit;
        }
        modify("Shortcut Dimension 1 Code")
        {
            Editable = CanEdit;
        }
        modify("Shortcut Dimension 2 Code")
        {
            Editable = CanEdit;
        }
        modify("GST Credit")
        {
            Editable = CanEdit;
        }
        addafter(Quantity)
        {
            field("Short Close Qty"; Rec."Short Close Qty")
            {
                ApplicationArea = All;
                tooltip = 'Specifies the quantity that has been short closed for the purchase order line.';
            }
            field(totalShortCloseQty; Rec."Total Short Close Qty")
            {
                tooltip = 'Specifies the total quantity that has been short closed for the purchase order line.';
                ApplicationArea = All;
            }
        }
        addafter("TDS Section Code")
        {
            field("Item Make Code"; Rec."Item Make Code")
            {
                ApplicationArea = All;
                Caption = 'Item Make Code';
                Editable = CanEdit;
                ToolTip = 'Specifies the unique code of the item make.';
            }
            field("Item Make Name"; Rec."Item Make Name")
            {
                ApplicationArea = All;
                Caption = 'Item Make Name';
                Editable = CanEdit;
                ToolTip = 'Specifies the name of the item make.';
            }
            field("Free Qty"; Rec."Free Qty")
            {
                ApplicationArea = All;
                Editable = CanEdit;
                ToolTip = 'Specifies a value Free QTY.';
            }
            field(Critical; Rec.Critical)
            {
                ApplicationArea = All;
                Caption = 'Critical Item';
                Editable = CanEdit;
                ToolTip = 'Specifies whether the item make is marked as critical.';
            }
            field(MRP; Rec.MRP)
            {
                ApplicationArea = All;
                //Editable = CanEditLineFields;
                ToolTip = 'Specifies The Value MRP';
                Editable = CanEdit;
            }
            field("Qty. per Unit of Measure"; Rec."Qty. per Unit of Measure")
            {
                ApplicationArea = All;
                Editable = CanEdit;
                tooltip = 'Specifies the quantity of the item per unit of measure.';
            }
            field(Scheme; Rec.Scheme)
            {
                ApplicationArea = All;
                //Editable = CanEditLineFields;
                ToolTip = 'Specifies a value Scheme';
                Editable = CanEdit;
            }
            field("Incl Free Qty in Sale Rate"; Rec."Incl Free Qty in Sale Rate")
            {
                ApplicationArea = All;
                Editable = CanEdit;
                ToolTip = 'Specifies The Value Incl Free Qty in Sale Rate';
            }
            field("Indent No."; Rec."Indent No.")
            {
                ApplicationArea = All;
                Visible = false;
                ToolTip = 'Specifies the Indent Number from which the item or requirement is being referenced.';
            }

            field("Indent Line No."; Rec."Indent Line No.")
            {
                ApplicationArea = All;
                Visible = false;
                ToolTip = 'Specifies the line number associated with the selected Indent Number.';
            }
            field("SNo."; Rec."SNo.")
            {
                ApplicationArea = All;
                Visible = false;
                Editable = false;
                ToolTip = 'Specify a value SNo.';
            }
            field("Margin Fix"; Rec."Margin Fix")
            {
                ApplicationArea = All;
                Editable = CanEdit;
                Caption = 'Type of RC';
                ToolTip = 'Specifies the margin fixing method for the item.';
            }
            field("Line Remarks"; Rec."Line Remarks")
            {
                ApplicationArea = All;
                //Editable = CanEdit;
                ToolTip = 'Specifies the Remarks for the item.';
            }
            field("Indent Line Remarks"; Rec."Indent Line Remarks")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Indent Line Remarks for the item.';
            }
            field("Short Close Reason"; Rec."Short Close Reason")
            {
                ApplicationArea = all;
                ShowMandatory = true;
                ToolTip = 'Short Close Reason';
            }
            field("Reason Code"; Rec."Cancel Reason")
            {
                ApplicationArea = all;
                ShowMandatory = true;
                ToolTip = 'Cancel Reason Code';
            }
            field("Cancelled Line"; Rec."Cancelled Line")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies whether the purchase order line has been cancelled.';
            }
            field("Cancelled Line Qty"; Rec."Cancelled Line Qty")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the outstanding quantity when the purchase order line was cancelled.';
            }
        }
    }
    actions
    {
        addlast(processing)
        {
            action("GRNWorkSheet")
            {
                ApplicationArea = All;
                Caption = 'GRN Work Sheet';
                Image = Create;
                Ellipsis = true;
                ToolTip = 'GRN Work Sheet';

                trigger OnAction()
                var
                    GRNWorkSheet: Record "E3 GRN Work Sheet";
                    PurchHdr: Record "Purchase Header";
                    PurchLine: Record "Purchase Line";
                begin
                    if not PurchHdr.Get(Rec."Document Type", Rec."Document No.") then
                        Error(
                            'Purchase Order %1 not found.',
                            Rec."Document No.");

                    if PurchHdr."Vendor Invoice No." = '' then
                        Error(
                            'Vendor Invoice No. cannot be blank. Please enter the Vendor Invoice No. before creating the GRN Worksheet.');

                    PurchLine.Reset();
                    PurchLine.SetRange("Document Type", Rec."Document Type");
                    PurchLine.SetRange("Document No.", Rec."Document No.");

                    // if PurchLine.IsEmpty() then
                    //     Error(
                    //         'No Purchase Order lines have Qty. to Receive greater than zero.');

                    // Check existing GRN Worksheet
                    // GRNWorkSheet.Reset();
                    // GRNWorkSheet.SetRange("PO No.", Rec."Document No.");

                    // if GRNWorkSheet.IsEmpty() then begin
                    // Create GRN Worksheet only first time
                    GRNWorkSheet.InitFromPurchaseLine(Rec."Document No.");
                    // end;

                    // Open GRN Worksheet
                    GRNWorkSheet.Reset();
                    GRNWorkSheet.SetRange("PO No.", Rec."Document No.");
                    updateGrnWorkSheet(rec);
                    Page.Run(Page::"E3 GRN Work Sheet", GRNWorkSheet);
                end;

            }
            action(ShortClosePoLine)
            {
                ApplicationArea = all;
                Caption = 'Short Close PO line';
                Image = Close;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Short Close PO Line';
                Visible = ShowShortClosePOLine;
                trigger OnAction()
                var
                    purchLine: Record "Purchase Line";
                    PurchHeader: Record "Purchase Header";

                begin
                    //CheckPoStatus();
                    rec.TestField("Short Close Reason");

                    PurchHeader.get(Rec."Document Type", Rec."Document No.");
                    // if PurchHeader.Status = PurchHeader.Status::Released then
                    //     ReleasePurchDoc.PerformManualReopen(PurchHeader);

                    if rec."Short Close Qty" <> 0 then begin
                        purchLine := Rec;
                        purchLine."Outstanding Quantity" := purchLine."Outstanding Quantity" - purchline."Short Close Qty";
                        purchLine.Validate("Outstanding Quantity");
                        purchLine."Outstanding Qty. (Base)" := purchLine."Outstanding Qty. (Base)" - purchLine."Short Close Qty" * purchLine."Qty. per Unit of Measure";
                        purchLine.Validate("Outstanding Qty. (Base)");
                        //  purchLine."Qty. to Receive" := purchline."Outstanding Quantity";
                        // purchLine."Qty. to Receive (Base)" := purchLine."Outstanding Quantity";
                        purchLine."Short Closed" := true;
                        purchline."Total Short Close Qty" += purchline."Short Close Qty";
                        purchline."Short Close Qty" := 0;
                        purchLine.Modify(true);
                        Message('Purchase line %1 has been short closed.', rec."Line No.");
                    end else
                        Message('Purchase line %1 has not short close qty.', rec."Line No.");
                end;
            }
            action(CanclePoLine)

            {
                ApplicationArea = all;
                Caption = 'Cancel PO line';
                Image = Cancel;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Cancel PO Line';
                Visible = ShowShortClosePOLine;
                trigger OnAction()
                var
                    IndentLine: Record "E3 Indent Line";
                    PurchaseHeader: Record "Purchase Header";
                    PurchaseLine: Record "Purchase Line";
                    CancelPOLines: Record "E3 Cancel PO Lines";
                begin
                    PurchaseHeader.Get(Rec."Document Type", Rec."Document No.");
                    // if PurchaseHeader.Status = PurchaseHeader.Status::Released then
                    //     ReleasePurchDoc.PerformManualReopen(PurchaseHeader);

                    // CheckPoStatus();
                    CurrPage.SaveRecord();
                    PurchaseLine.LockTable();
                    PurchaseLine.Get(Rec."Document Type", Rec."Document No.", Rec."Line No.");
                    PurchaseLine.TestField("Cancelled Line", false);
                    PurchaseLine.TestField("Cancel Reason");
                    PurchaseLine.TestField("Qty. Invoiced (Base)", 0);
                    PurchaseLine.TestField("Qty. Received (Base)", 0);
                    // Preserve the quantity before cancellation.
                    PurchaseLine."Cancelled Line Qty" := PurchaseLine.Quantity;

                    CancelPOLines.TransferFields(PurchaseLine);
                    CancelPOLines.Insert();

                    //PurchaseLine.Validate(Quantity, 0);//ak
                    PurchaseLine."Outstanding Quantity" := 0;
                    PurchaseLine."Outstanding Qty. (Base)" := 0;
                    PurchaseLine."Qty. to Receive" := 0;
                    PurchaseLine."Qty. to Receive (Base)" := 0;
                    PurchaseLine."Qty. to Invoice" := 0;
                    PurchaseLine."Qty. to Invoice (Base)" := 0;
                    PurchaseLine."Short Close Qty" := 0;
                    PurchaseLine."Cancelled Line" := true;
                    PurchaseLine.Modify(true);

                    IndentLine.SetRange("Purchase Order No.", PurchaseLine."Document No.");
                    IndentLine.SetRange("Order Line No.", PurchaseLine."Line No.");
                    if IndentLine.FindSet(true) then
                        repeat
                            ReleaseCancelledLineIndent(IndentLine);
                        until IndentLine.Next() = 0;

                    if PurchaseLine."Indent No." <> '' then
                        if IndentLine.Get(PurchaseLine."Indent No.", PurchaseLine."Indent Line No.") then
                            if (IndentLine."Purchase Order No." = PurchaseLine."Document No.") and
                               (IndentLine."Order Line No." = 0)
                            then
                                ReleaseCancelledLineIndent(IndentLine);

                    Rec := PurchaseLine;
                    CurrPage.Update(false);
                    Message('Purchase line %1 has been cancelled.', Rec."Line No.");
                end;

            }
            action("Group Indent Lines")
            {
                ApplicationArea = All;
                Caption = 'Group Indent Lines';
                Image = Group;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Select multiple indent lines and create one grouped purchase order line for the same item.';

                trigger OnAction()
                var
                    PurchHeader: Record "Purchase Header";
                    IndentHeader: Record "E3 Indent Header";
                begin
                    PurchHeader.SetRange("Document Type", rec."Document Type");
                    PurchHeader.SetRange("No.", rec."Document No.");
                    if PurchHeader.FindFirst() then;

                    PurchHeader.Reset();
                    IndentHeader.Reset();
                    IndentHeader.SetRange(Status, IndentHeader.Status::Approved);
                    IndentHeader.SetRange(Released, true);
                    GroupIndentLines(PurchHeader."Item Make Code", PurchHeader);
                end;
            }
            action("Validate Purch Price")
            {
                ApplicationArea = All;
                tooltip = 'Validate the purchase line price from the applicable RC Price based on Item Make Code.';
                Caption = 'Validate Purch Price & Discount';
                Image = Price;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    PurchHeader: Record "Purchase Header";
                begin
                    ValidatePurchasePrice();
                    ValidatePurchaseDiscount();
                    if not PurchHeader.Get(Rec."Document Type", Rec."Document No.") then
                        Error(
                            'Purchase Order %1 not found.',
                            Rec."Document No.");

                    // Mark Price Check as completed
                    PurchHeader."Price Check" := true;
                    PurchHeader.Modify(true);

                    CurrPage.Update(false);

                    Message(
                        'Purchase Price & Discount validated successfully.');
                end;
            }
            action("Validate Purch Discount")
            {
                ApplicationArea = All;
                Caption = 'Validate Purch Discount';
                Image = Discount;
                Promoted = true;
                visible = false;
                PromotedCategory = Process;
                ToolTip = 'Update the purchase line discount percentage from the applicable RC Discount based on Item Make Code.';

                trigger OnAction()
                begin
                    ValidatePurchaseDiscount();
                    CurrPage.Update(false);
                end;
            }
            action("Get Shipment Lines")
            {
                ApplicationArea = All;
                Image = ShipmentLines;
                ToolTip = 'Get posted shipment lines matching the current location.';
                Caption = 'Get Shipment Lines';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    SalesShipmentLine: Record "Sales Shipment Line";
                    PurchHeader: Record "Purchase Header";
                    ShipmentLineProc: Codeunit "Shipment Line Processing";
                    GetShipmentLinesPage: Page "Posted Sales Shipment Lines";
                begin
                    PurchHeader.Get(Rec."Document Type", Rec."Document No.");

                    PurchHeader.TestField("Document Type", PurchHeader."Document Type"::Order);
                    PurchHeader.TestField("Buy-from Vendor No.");
                    PurchHeader.TestField("Location Code");

                    // Filter Sales Shipment Lines for location, open qty, AND unprocessed lines
                    SalesShipmentLine.Reset();
                    SalesShipmentLine.setfilter("E3 Indent Line", '%1', true);
                    //  SalesShipmentLine.SetFilter("Qty. Shipped Not Invoiced", '>0');
                    SalesShipmentLine.SetRange("Purchase Line Created", false);

                    GetShipmentLinesPage.SetTableView(SalesShipmentLine);
                    GetShipmentLinesPage.LookupMode(true);

                    if GetShipmentLinesPage.RunModal() = ACTION::LookupOK then begin
                        GetShipmentLinesPage.SetSelectionFilter(SalesShipmentLine);

                        if SalesShipmentLine.FindSet() then
                            repeat
                                // Call codeunit with elevated permissions
                                ShipmentLineProc.InsertPurchaseLineFromShipment(PurchHeader, SalesShipmentLine);
                            until SalesShipmentLine.Next() = 0;
                    end;
                end;
            }
        }
    }


    local procedure GetIndentLines()
    var
        IndentLine: Record "E3 Indent Line";
        GetIndentLinesPage: Page "E3 Get Indent Lines";
    begin
        IndentLine.Reset();
        IndentLine.SetRange(Type, IndentLine.Type::Item);
        IndentLine.SetRange("Released", false);
        IndentLine.SetRange("PO Created", false);
        if IndentLine.IsEmpty() then
            Error('No released indent lines are available for purchase order creation.');
        GetIndentLinesPage.SetTableView(IndentLine);
        GetIndentLinesPage.LookupMode(true);
        if GetIndentLinesPage.RunModal() = Action::LookupOK then begin
            GetIndentLinesPage.SetSelectionFilter(IndentLine);
            if IndentLine.FindSet() then
                repeat
                    CreatePurchaseLineFromIndent(IndentLine);
                until IndentLine.Next() = 0;
        end;
        CurrPage.Update(false);
    end;

    local procedure CreatePurchaseLineFromIndent(IndentLine: Record "E3 Indent Line")
    var
        PurchLine: Record "Purchase Line";
        Location: Record Location;
    begin
        if PurchaseLineAlreadyExists(IndentLine) then
            exit;
        PurchLine.Init();

        PurchLine."Document Type" := Rec."Document Type";
        PurchLine."Document No." := Rec."Document No.";

        PurchLine."Line No." := GetNextPurchaseLineNo();
        PurchLine.Validate(Type, PurchLine.Type::Item);
        PurchLine.Validate("No.", IndentLine."No.");
        PurchLine.Description := IndentLine.Description;
        PurchLine.Validate(Quantity, IndentLine."Approved Qty");
        if IndentLine.Remarks = 'Free Qty' then
            PurchLine.Validate("Direct Unit Cost", 0)
        else
            PurchLine.Validate(
                "Direct Unit Cost",
                IndentLine."Unit Cost");
        PurchLine.Validate("Direct Unit Cost", IndentLine."Unit Cost");
        PurchLine."Entry No." := IndentLine."Entry No.";
        // if IndentLine."Location Code" <> '' then
        //     PurchLine.Validate("Location Code", IndentLine."Location Code");
        if Location.Get(IndentLine."Location Code") then
            PurchLine.Validate("GST Credit", Location."GST Credit");
        if IndentLine."Purch. Unit of Measure" <> '' then
            PurchLine.Validate("Unit of Measure Code", IndentLine."Purch. Unit of Measure");
        PurchLine."Indent No." := IndentLine."Document No.";

        PurchLine."Indent Line No." := IndentLine."Line No.";
        PurchLine."Item Make Code" := IndentLine."Item Make Code";
        PurchLine."Item Make Name" := IndentLine."Item Make Name";
        PurchLine.Critical := IndentLine."Critical Item";
        PurchLine.MRP := IndentLine.MRP;
        PurchLine.Scheme := IndentLine.Scheme;
        PurchLine."SNo." := IndentLine."SNo.";
        PurchLine."Incl Free Qty in Sale Rate" := IndentLine."Incl Free Qty in Sale Rate";
        PurchLine."Indent Line Remarks" := IndentLine.Remarks;
        if IndentLine.Remarks = 'Free Qty' then
            PurchLine.FOC := true;
        PurchLine.Insert(true);
        UpdateIndentLine(IndentLine, PurchLine."Line No.");

    end;

    local procedure UpdateIndentLine(
        var IndentLine: Record "E3 Indent Line"; PurchaseLineNo: Integer)
    begin
        IndentLine."Purchase Order No." := Rec."Document No.";
        IndentLine."Order Line No." := PurchaseLineNo;

        IndentLine."PO Created" := true;

        IndentLine.Modify(true);
    end;

    local procedure ReleaseCancelledLineIndent(var IndentLine: Record "E3 Indent Line")
    begin
        IndentLine."PO Created" := false;
        IndentLine."Purchase Order No." := '';
        IndentLine."Order Line No." := 0;
        IndentLine."Closed Indent Grouped Line" := false;
        IndentLine."Released Stock Issue" := false;
        IndentLine.Modify();
    end;

    local procedure PurchaseLineAlreadyExists(
        IndentLine: Record "E3 Indent Line"): Boolean
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.Reset();
        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."Document No.");
        PurchLine.SetRange("Indent No.", IndentLine."Document No.");
        PurchLine.SetRange("Indent Line No.", IndentLine."Line No.");
        PurchLine.SetRange("Cancelled Line", false);

        exit(PurchLine.FindFirst());
    end;

    local procedure GetNextPurchaseLineNo(): Integer
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.Reset();
        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."Document No.");

        if PurchLine.FindLast() then
            exit(PurchLine."Line No." + 10000);

        exit(10000);
    end;

    local procedure ValidatePurchasePrice()
    var
        PurchLine: Record "Purchase Line";
        PRC: Record "E3 Rate Contract Line";
    begin
        PurchLine.Reset();
        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."Document No.");
        PurchLine.SetRange(Type, PurchLine.Type::Item);

        if PurchLine.FindSet() then
            repeat
                if PurchLine."No." <> '' then begin
                    PRC.Reset();
                    prc.CalcFields("Make Code H");
                    PRC.SetRange("Product No.", PurchLine."No.");
                    PRC.SetRange("Make Code H", PurchLine."Item Make Code");
                    PRC.SetCurrentKey(SystemCreatedAt);
                    PRC.SetAscending(SystemCreatedAt, false);
                    if PRC.Find('-') then begin
                        if PurchLine.FOC then begin
                            PurchLine.Validate("Direct Unit Cost", 0);
                        end else begin
                            PurchLine.Validate("Direct Unit Cost", PRC.Price);
                        end;
                        PurchLine.Validate(MRP, PRC.MRP);
                        PurchLine.Validate(Scheme, PRC.Scheme);
                        PurchLine."Incl Free Qty in Sale Rate" := PRC."Incl Free Qty in Sale Rate";
                        PurchLine.Validate("Free Qty", PRC."Free Qty");
                        PurchLine.Validate("PO Qty", PRC."PO Qty");
                        PurchLine.Modify(true);
                    end;
                end;
            until PurchLine.Next() = 0;
    end;

    local procedure ValidatePurchaseDiscount()
    var
        PurchLine: Record "Purchase Line";
        PurchHeader: Record "Purchase Header";
        RCDiscountLine: Record "E3 RC Discount Line";
    begin
        PurchHeader.Get(Rec."Document Type", Rec."Document No.");

        PurchLine.Reset();
        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."Document No.");

        if PurchLine.FindSet(true) then
            repeat
                if PurchLine."No." = '' then
                    continue;

                if PurchLine."Item Make Code" = '' then
                    continue;

                RCDiscountLine.Reset();

                // Vendor-wise filter
                RCDiscountLine.SetRange("Vendor Code", PurchHeader."Buy-from Vendor No.");

                // Make-wise filter
                RCDiscountLine.SetRange("Make Code", PurchLine."Item Make Code");
                RCDiscountLine.SetCurrentKey(SystemCreatedAt);
                RCDiscountLine.SetAscending(SystemCreatedAt, false);

                if RCDiscountLine.FindFirst() then begin
                    PurchLine.Validate("Line Discount %", RCDiscountLine."Line Discount %");

                    PurchLine.Modify(true);
                end;

            until PurchLine.Next() = 0;
    end;

    local procedure GroupIndentLines(var ItemMakeCode: Code[20]; PurchHeader: Record "Purchase Header")
    var
        IndentLine: Record "E3 Indent Line";
        SelectedIndentLine: Record "E3 Indent Line" temporary;
        SelectedLines: Record "E3 Indent Line" temporary;
        CurrentLine: Record "E3 Indent Line" temporary;
        GetGroupingIndentLinesPage: Page "E3 Get Groupping Indent Lines";
        ProcessedGroups: Dictionary of [Text, Boolean];
        GroupKey: Text;
        GroupedPurchaseLineNo: Integer;
        TotalQty: Decimal;
        FirstIndentLine: Record "E3 Indent Line";
        CommonMakeCode: Code[20];
        IsFirstLine: Boolean;
    begin
        // 1. Initial base filters (DO NOT filter by Item Make Code here)
        IndentLine.Reset();
        IndentLine.SetRange("Released Stock Issue Purchase", true);
        IndentLine.SetFilter(Remarks, 'PO Qty|Free Qty');
        IndentLine.SetRange("PO Created", false);
        if PurchHeader."Item Make Code" <> '' then
            IndentLine.SetRange("Item Make Code", PurchHeader."Item Make Code");
        if IndentLine.IsEmpty() then
            Error('No indent lines are available for grouping.');

        // Release SQL write lock before running modal page
        CurrPage.SaveRecord();
        Commit();

        // 2. Open lookup page showing ALL unfiltered records
        // GetGroupingIndentLinesPage.SetTableView(IndentLine);
        // GetGroupingIndentLinesPage.LookupMode(true);

        // if GetGroupingIndentLinesPage.RunModal() <> Action::LookupOK then
        //     exit;
        // 2. Pass the Purchase Order details to the lookup page
        GetGroupingIndentLinesPage.SetPurchaseOrder(PurchHeader."Document Type", PurchHeader."No.");
        GetGroupingIndentLinesPage.SetTableView(IndentLine);
        GetGroupingIndentLinesPage.LookupMode(true);

        if GetGroupingIndentLinesPage.RunModal() <> Action::LookupOK then
            exit;

        // 3. Fetch ONLY user-selected lines into the temporary buffer
        GetGroupingIndentLinesPage.GetSelectedLines(SelectedIndentLine);

        if not SelectedIndentLine.FindSet() then
            exit;

        // 4. Validate that all selected lines have the exact same Item Make Code
        IsFirstLine := true;
        CommonMakeCode := '';

        repeat
            if IsFirstLine then begin
                CommonMakeCode := SelectedIndentLine."Item Make Code";
                IsFirstLine := false;
            end else begin
                if SelectedIndentLine."Item Make Code" <> CommonMakeCode then
                    Error('Selected indent lines must have the same Item Make Code. Found different codes: %1 and %2.', CommonMakeCode, SelectedIndentLine."Item Make Code");
            end;

            // Populate processing buffers
            SelectedLines := SelectedIndentLine;
            SelectedLines.Insert();
            CurrentLine := SelectedIndentLine;
            CurrentLine.Insert();
        until SelectedIndentLine.Next() = 0;

        //  if CommonMakeCode = '' then
        //    Error('The selected indent lines do not have a valid Item Make Code assigned.');

        // 5. Update Purchase Header with the verified Make Code
        ItemMakeCode := CommonMakeCode;
        if (CommonMakeCode <> '') then begin
            PurchHeader.Validate("Item Make Code", ItemMakeCode);
            PurchHeader.Modify(true);
        end;


        CurrentLine.Reset();

        // 6. Group selected lines by Item No., Description, and Remarks
        if CurrentLine.FindSet() then
            repeat
                GroupKey := CurrentLine."No." + '|' + CurrentLine.Description + '|' + CurrentLine.Remarks;

                if not ProcessedGroups.ContainsKey(GroupKey) then begin
                    ProcessedGroups.Add(GroupKey, true);

                    TotalQty := 0;
                    Clear(FirstIndentLine);

                    // Calculate cumulative quantity for current group
                    SelectedLines.Reset();
                    SelectedLines.SetRange("No.", CurrentLine."No.");
                    SelectedLines.SetRange(Description, CurrentLine.Description);
                    SelectedLines.SetRange(Remarks, CurrentLine.Remarks);

                    if SelectedLines.FindSet() then
                        repeat
                            TotalQty := TotalQty + SelectedLines."Requested Qty";
                            if FirstIndentLine."Document No." = '' then
                                FirstIndentLine.Get(SelectedLines."Document No.", SelectedLines."Line No.");
                        until SelectedLines.Next() = 0;

                    GroupedPurchaseLineNo := 0;
                    // Create the grouped Purchase Line
                    if (FirstIndentLine."Document No." <> '') and (TotalQty <> 0) then
                        //CreateGroupedPurchaseLine(FirstIndentLine, TotalQty);
                        GroupedPurchaseLineNo := CreateGroupedPurchaseLine(FirstIndentLine, TotalQty);

                    // Mark processed Indent Lines as closed and linked to Purchase Order
                    SelectedLines.Reset();
                    SelectedLines.SetRange("No.", CurrentLine."No.");
                    SelectedLines.SetRange(Description, CurrentLine.Description);
                    SelectedLines.SetRange(Remarks, CurrentLine.Remarks);

                    if (GroupedPurchaseLineNo <> 0) and SelectedLines.FindSet() then
                        repeat
                            if IndentLine.Get(SelectedLines."Document No.", SelectedLines."Line No.") then begin
                                IndentLine."Purchase Order No." := PurchHeader."No.";
                                IndentLine."Order Line No." := GroupedPurchaseLineNo;
                                IndentLine."PO Created" := true;
                                IndentLine."Closed Indent Grouped Line" := true;
                                IndentLine."Released Stock Issue" := true;
                                IndentLine.Modify(true);
                            end;
                        until SelectedLines.Next() = 0;

                end;
            until CurrentLine.Next() = 0;

        CurrPage.Update(false);
        Message('Selected indent lines have been grouped and added to the purchase order.');
    end;

    local procedure GroupIndentLinesBackup(var ItemMakeCode: code[20])
    var
        IndentLine: Record "E3 Indent Line";
        SelectedIndentLine: Record "E3 Indent Line";
        SelectedLines: Record "E3 Indent Line" temporary;
        CurrentLine: Record "E3 Indent Line" temporary;
        GetGroupingIndentLinesPage: Page "E3 Get Groupping Indent Lines";
        ProcessedGroups: Dictionary of [Text, Boolean];
        GroupKey: Text;
        TotalQty: Decimal;
        FirstIndentLine: Record "E3 Indent Line";
        FirstMakeCode: Code[50];
    begin
        IndentLine.Reset();
        IndentLine.SetRange("Released Stock Issue Purchase", true);
        IndentLine.SetFilter(Remarks, 'PO Qty|Free Qty');
        IndentLine.SetRange("PO Created", false);
        if ItemMakeCode <> '' then
            IndentLine.SetFilter("Item Make Code", ItemMakeCode);

        if IndentLine.IsEmpty() then
            Error('No indent lines are available for grouping.');

        GetGroupingIndentLinesPage.SetTableView(IndentLine);
        GetGroupingIndentLinesPage.LookupMode(true);

        if GetGroupingIndentLinesPage.RunModal() <> Action::LookupOK then
            exit;

        GetGroupingIndentLinesPage.SetSelectionFilter(SelectedIndentLine);

        if not SelectedIndentLine.FindSet() then
            exit;
        Clear(FirstMakeCode);

        repeat
            if FirstMakeCode = '' then
                FirstMakeCode := SelectedIndentLine."Item Make Code"
            else
                if FirstMakeCode <> SelectedIndentLine."Item Make Code" then
                    Error(
                        'Selected indent lines have different Make Codes. Make Code must be the same for all selected lines.');

            SelectedLines := SelectedIndentLine;
            SelectedLines.Insert();
        until SelectedIndentLine.Next() = 0;

        SelectedLines.Reset();

        if SelectedLines.FindSet() then
            repeat
                CurrentLine := SelectedLines;
                CurrentLine.Insert();
            until SelectedLines.Next() = 0;
        CurrentLine.Reset();

        if CurrentLine.FindSet() then
            repeat
                GroupKey :=
                    CurrentLine."No." + '|' +
                    CurrentLine.Description + '|' +
                    CurrentLine.Remarks;
                if not ProcessedGroups.ContainsKey(GroupKey) then begin

                    ProcessedGroups.Add(GroupKey, true);

                    TotalQty := 0;
                    Clear(FirstIndentLine);
                    SelectedLines.Reset();
                    SelectedLines.SetRange("No.", CurrentLine."No.");
                    SelectedLines.SetRange(Description, CurrentLine.Description);
                    SelectedLines.SetRange(Remarks, CurrentLine.Remarks);
                    if SelectedLines.FindSet() then
                        repeat
                            TotalQty := TotalQty + SelectedLines."Requested Qty";
                            if FirstIndentLine."Document No." = '' then
                                FirstIndentLine.Get(SelectedLines."Document No.", SelectedLines."Line No.");
                        until SelectedLines.Next() = 0;
                    if FirstIndentLine."Document No." <> '' then begin
                        if TotalQty <> 0 then begin
                            CreateGroupedPurchaseLine(FirstIndentLine, TotalQty);

                        end;

                    end;

                    SelectedLines.Reset();
                    SelectedLines.SetRange("No.", CurrentLine."No.");
                    SelectedLines.SetRange(Description, CurrentLine.Description);
                    SelectedLines.SetRange(Remarks, CurrentLine.Remarks);
                    if SelectedLines.FindSet() then
                        repeat

                            if IndentLine.Get(SelectedLines."Document No.", SelectedLines."Line No.") then begin
                                IndentLine."Purchase Order No." := Rec."Document No.";
                                IndentLine."Order Line No." := Rec."Line No.";
                                IndentLine."PO Created" := true;
                                IndentLine."Closed Indent Grouped Line" := true;
                                IndentLine."Released Stock Issue" := true;
                                IndentLine.Modify(true);
                            end;
                        until SelectedLines.Next() = 0;
                end;
            until CurrentLine.Next() = 0;
        CurrPage.Update(false);
        Message('Selected indent lines have been grouped and added to the purchase order.');
    end;

    local procedure IsGroupProcessed(
        var GroupLine: Record "E3 Indent Line" temporary;
        ItemNo: Code[20];
        Description: Text[100]): Boolean
    begin
        GroupLine.Reset();
        GroupLine.SetRange("No.", ItemNo);
        GroupLine.SetRange(Description, Description);

        exit(GroupLine.FindFirst());
    end;


    local procedure CreateGroupedPurchaseLine(
    FirstIndentLine: Record "E3 Indent Line";
    TotalQty: Decimal): Integer
    var
        PurchLine: Record "Purchase Line";
        Location: Record Location;
    begin
        if FirstIndentLine."No." = '' then
            exit(0);

        if TotalQty = 0 then
            exit(0);

        PurchLine.Init();

        PurchLine."Document Type" := Rec."Document Type";
        PurchLine."Document No." := Rec."Document No.";
        PurchLine."Line No." := GetNextPurchaseLineNo();
        PurchLine.Validate(Type, PurchLine.Type::Item);
        PurchLine.Validate("No.", FirstIndentLine."No.");

        PurchLine.Description := FirstIndentLine.Description;

        // GROUPED QUANTITY
        PurchLine.Validate(Quantity, TotalQty);

        PurchLine.Validate("Direct Unit Cost", FirstIndentLine."Unit Cost");

        // if FirstIndentLine."Location Code" <> '' then
        //     PurchLine.Validate("Location Code",FirstIndentLine."Location Code");
        if Location.Get(FirstIndentLine."Location Code") then
            PurchLine.Validate("GST Credit", Location."GST Credit");

        if FirstIndentLine."Purch. Unit of Measure" <> '' then
            PurchLine.Validate("Unit of Measure Code", FirstIndentLine."Purch. Unit of Measure");

        // PurchLine."Indent No." := FirstIndentLine."Document No.";
        // PurchLine."Indent Line No." := FirstIndentLine."Line No.";
        PurchLine."Item Make Code" := FirstIndentLine."Item Make Code";
        PurchLine."Item Make Name" := FirstIndentLine."Item Make Name";
        PurchLine.Critical := FirstIndentLine."Critical Item";
        PurchLine.MRP := FirstIndentLine.MRP;
        PurchLine.Scheme := FirstIndentLine.Scheme;
        PurchLine."SNo." := FirstIndentLine."SNo.";
        PurchLine."Incl Free Qty in Sale Rate" := FirstIndentLine."Incl Free Qty in Sale Rate";
        PurchLine."Indent Line Remarks" := FirstIndentLine.Remarks;
        // FREE QTY = FOC
        if FirstIndentLine.Remarks = 'Free Qty' then
            PurchLine.FOC := true;

        PurchLine.Insert(true);
        exit(PurchLine."Line No.");
    end;

    var
        IsLineEditable: Boolean;
        UserSetup: Record "User Setup";
        CanEditLineFields: Boolean;
        PurchHeader: Record "Purchase Header";
        CanEdit: Boolean;
        ShowShortClosePOLine: Boolean;

    trigger OnOpenPage()
    begin
        if UserSetup.Get(UserId()) then
            ShowShortClosePOLine := UserSetup."PO Cancel/Shortclose";
    end;

    trigger OnAfterGetCurrRecord()
    begin
        SetLineEditable();
        // if Rec."Indent Line Remarks" = '' then begin
        //     IsLineEditable := true;
        // end else begin
        //     IsLineEditable := false;
        //     if UserSetup.Get(UserId) then
        //         IsLineEditable := UserSetup."PO Line Modify";
        // end;
    end;

    trigger OnAfterGetRecord()
    begin
        SetLineEditable();
    end;

    local procedure SetLineEditable()
    begin
        CanEditLineFields := false;
        IsLineEditable := true;

        // Purchase Header Status
        if PurchHeader.Get(Rec."Document Type", Rec."Document No.") then begin
            if PurchHeader.Status = PurchHeader.Status::Open then
                CanEditLineFields := true;
        end;

        // Indent Line Remarks / User Setup condition
        if Rec."Indent Line Remarks" <> '' then begin
            IsLineEditable := false;

            if UserSetup.Get(UserId) then
                IsLineEditable := UserSetup."PO Line Modify";
        end;

        // Final editable condition
        CanEdit := CanEditLineFields and IsLineEditable;
    end;

    local procedure CheckPoStatus()
    var
        PurchaseHeader: Record "Purchase Header";
    begin
        PurchaseHeader.get(rec."Document Type", rec."Document No.");
        if PurchaseHeader.Status <> PurchaseHeader.Status::Open then
            Error('Purchase order should be open');
    end;

    local procedure updateGrnWorkSheet(PurchaseLine: Record "Purchase Line")
    var
        PurchLine: Record "Purchase Line";
        GRNWorksheet: Record "E3 GRN Work Sheet";
    begin

        // PurchLine.Reset();
        // PurchLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
        // PurchLine.SetRange("Document No.", PurchaseLine."Document No.");
        // if PurchLine.FindSet() then
        //     repeat
        //         GRNWorksheet.Reset();
        //         GRNWorksheet.SetRange("PO No.", PurchLine."Document No.");
        //         GRNWorksheet.SetRange("Orig. Line No.", PurchLine."Line No.");
        //         if GRNWorksheet.FindSet() then
        //             repeat
        //                 GRNWorksheet."Quantity Received" := PurchLine."Qty. Received (Base)";
        //                 if GRNWorksheet."PO Qty" <> PurchLine."Qty. Received (Base)" then
        //                     GRNWorksheet."Receipt Created" := false;
        //                 GRNWorksheet.Modify(false);
        //             until GRNWorksheet.Next() = 0;
        //     until PurchLine.Next() = 0;

    end;
}