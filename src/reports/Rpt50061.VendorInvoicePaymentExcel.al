report 50061 "Vendor Invoice Payment Excel"
{
    Caption = 'Vendor Invoice & Payment Statement (Excel)';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(VendorNumber; VendorNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor No.';
                        TableRelation = Vendor."No.";
                        ToolTip = 'Specifies the pay-to vendor for the statement.';
                    }
                    field(FromDate; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Invoice Start Date';
                        ToolTip = 'Specifies the first invoice posting date to include.';
                    }
                    field(ToDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Invoice End Date';
                        ToolTip = 'Specifies the last invoice posting date to include.';
                    }
                    field(CutoffDate; AsOfDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Payments As of Date';
                        ToolTip = 'Specifies the cutoff for payments, applications, and remaining balances. A blank value uses the invoice end date.';
                    }
                    field(ProjectName; ProjectDescription)
                    {
                        ApplicationArea = All;
                        Caption = 'Project Name';
                        ToolTip = 'Specifies an optional project label for the Excel heading.';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    var
        Vendor: Record Vendor;
        Invoice: Record "Purch. Inv. Header";
        CompanyInfo: Record "Company Information";
    begin
        if VendorNo = '' then
            Error('Select a vendor.');
        Vendor.Get(VendorNo);
        if (StartDate = 0D) or (EndDate = 0D) or (StartDate > EndDate) then
            Error('Enter a valid invoice posting date range.');
        if AsOfDate = 0D then
            AsOfDate := EndDate;
        if AsOfDate < EndDate then
            Error('The payments as of date must be on or after the invoice end date.');

        CompanyInfo.Get();
        GeneralLedgerSetup.Get();
        Invoice.SetCurrentKey("Posting Date");
        Invoice.SetRange("Pay-to Vendor No.", VendorNo);
        Invoice.SetRange("Posting Date", StartDate, EndDate);
        if not Invoice.FindSet() then
            Error('No posted purchase invoices were found for vendor %1 in the selected date range.', VendorNo);

        WriteHeading(CompanyInfo.Name, Vendor);
        repeat
            WriteInvoice(Invoice);
        until Invoice.Next() = 0;
        WriteTotals();

        ExcelBuffer.CreateNewBook(SheetNameLbl);
        SetColumnWidths();
        ExcelBuffer.WriteSheet(SheetNameLbl, CompanyName(), UserId());
        ExcelBuffer.CloseBook();
        ExcelBuffer.SetFriendlyFilename('Vendor Invoice Payment Statement');
        ExcelBuffer.OpenExcel();
    end;

    local procedure SetColumnWidths()
    begin
        ExcelBuffer.SetColumnWidth('A', 8);
        ExcelBuffer.SetColumnWidth('B', 30);
        ExcelBuffer.SetColumnWidth('C', 15);
        ExcelBuffer.SetColumnWidth('D', 18);
        ExcelBuffer.SetColumnWidth('E', 18);
        ExcelBuffer.SetColumnWidth('F', 18);
        ExcelBuffer.SetColumnWidth('G', 18);
        ExcelBuffer.SetColumnWidth('H', 25);
        ExcelBuffer.SetColumnWidth('I', 18);
        ExcelBuffer.SetColumnWidth('J', 18);
        ExcelBuffer.SetColumnWidth('K', 18);
        ExcelBuffer.SetColumnWidth('L', 31);
        ExcelBuffer.SetColumnWidth('M', 33);
        ExcelBuffer.SetColumnWidth('N', 18);
        ExcelBuffer.SetColumnWidth('O', 20);
        ExcelBuffer.SetColumnWidth('P', 15);
        ExcelBuffer.SetColumnWidth('Q', 22);
    end;

    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        GeneralLedgerSetup: Record "General Ledger Setup";
        VendorNo: Code[20];
        StartDate: Date;
        EndDate: Date;
        AsOfDate: Date;
        ProjectDescription: Text[100];
        RowNo: Integer;
        InvoiceCount: Integer;
        Totals: array[17] of Decimal;
        InvoiceMismatch: Boolean;
        SheetNameLbl: Label 'Vendor Statement';

    local procedure WriteHeading(CompanyLabel: Text; Vendor: Record Vendor)
    begin
        PutText(1, 1, CompanyLabel, true);
        PutText(2, 1, StrSubstNo('VENDOR INVOICE & PAYMENT STATEMENT - %1', Vendor.Name), true);
        PutText(3, 1, StrSubstNo('Vendor %1    GSTIN %2    PAN %3', Vendor."No.", Vendor."GST Registration No.", Vendor."P.A.N. No."), false);
        if ProjectDescription <> '' then
            PutText(4, 1, StrSubstNo('Project %1', ProjectDescription), false);
        PutText(5, 1, StrSubstNo('Invoices posted %1 to %2 | Payments as of %3 | Currency %4 (LCY)', StartDate, EndDate, AsOfDate, GeneralLedgerSetup."LCY Code"), false);
        PutText(7, 1, 'S. No.', true);
        PutText(7, 2, 'Vendor Invoice No.', true);
        PutText(7, 3, 'Invoice Date', true);
        PutText(7, 4, 'Basic Amount', true);
        PutText(7, 5, 'CGST', true);
        PutText(7, 6, 'SGST / UTGST', true);
        PutText(7, 7, 'IGST', true);
        PutText(7, 8, 'Total GST (incl. Cess)', true);
        PutText(7, 9, 'Invoice Amount', true);
        PutText(7, 10, 'TDS Deducted', true);
        PutText(7, 11, 'Net Payable', true);
        PutText(7, 12, 'Amount Paid', true);
        PutText(7, 13, 'Balance', true);
        PutText(7, 14, 'Payment Amount', true);
        PutText(7, 15, 'Voucher No.', true);
        PutText(7, 16, 'Payment Date', true);
        PutText(7, 17, 'Other Adjustments', true);
        PutText(8, 4, 'A', true);
        PutText(8, 8, 'B', true);
        PutText(8, 9, 'C = A + B', true);
        PutText(8, 10, 'D', true);
        PutText(8, 11, 'E = C - D', true);
        PutText(8, 12, 'F', true);
        PutText(8, 13, 'G = E - F - Other Adjustments', true);
        PutText(8, 14, 'H', true);
        RowNo := 9;
    end;

    local procedure WriteInvoice(var Invoice: Record "Purch. Inv. Header")
    var
        InvoiceEntry: Record "Vendor Ledger Entry";
        PaymentEntry: Record "Vendor Ledger Entry";
        Detail: Record "Detailed Vendor Ledg. Entry";
        PaymentAmounts: Dictionary of [Integer, Decimal];
        ProcessedDetails: Dictionary of [Integer, Boolean];
        PaymentEntryNo: Integer;
        InvoiceRow: Integer;
        ColumnNo: Integer;
        Amounts: array[17] of Decimal;
        AppliedAmount: Decimal;
        OriginalPayable: Decimal;
        MissingLedgerEntryErr: Label 'The vendor ledger entry for posted purchase invoice %1 could not be found.';
    begin
        if not FindInvoiceEntry(Invoice, InvoiceEntry) then
            Error(MissingLedgerEntryErr, Invoice."No.");

        InvoiceEntry.SetRange("Date Filter", 0D, AsOfDate);
        InvoiceEntry.CalcFields("Original Amt. (LCY)", "Remaining Amt. (LCY)");
        OriginalPayable := -InvoiceEntry."Original Amt. (LCY)";
        Amounts[13] := -InvoiceEntry."Remaining Amt. (LCY)";

        Invoice.CalcFields(Amount);
        Amounts[4] := Invoice.Amount;
        if Invoice."Currency Code" <> '' then begin
            Invoice.TestField("Currency Factor");
            Amounts[4] := Round(Amounts[4] / Invoice."Currency Factor", GeneralLedgerSetup."Amount Rounding Precision");
        end;
        GetGST(InvoiceEntry, Amounts);
        Amounts[9] := Amounts[4] + Amounts[8];
        Amounts[10] := GetTDS(InvoiceEntry);
        Amounts[11] := Amounts[9] - Amounts[10];
        InvoiceMismatch := InvoiceMismatch or (Abs(Amounts[11] - OriginalPayable) >= GeneralLedgerSetup."Amount Rounding Precision");

        Detail.SetRange("Vendor Ledger Entry No.", InvoiceEntry."Entry No.");
        Detail.SetRange("Entry Type", Detail."Entry Type"::Application);
        Detail.SetRange("Posting Date", 0D, AsOfDate);
        InvoiceRow := RowNo + 1;
        RowNo := InvoiceRow;
        if Detail.FindSet() then
            repeat
                if IsApplicationActive(Detail) then
                    CollectPayment(Detail, PaymentAmounts, ProcessedDetails);
            until Detail.Next() = 0;

        foreach PaymentEntryNo in PaymentAmounts.Keys() do begin
            AppliedAmount := PaymentAmounts.Get(PaymentEntryNo);
            if AppliedAmount <> 0 then begin
                PaymentEntry.Get(PaymentEntryNo);
                PutAmount(RowNo, 14, AppliedAmount, false);
                PutText(RowNo, 15, PaymentEntry."Document No.", false);
                PutDate(RowNo, 16, PaymentEntry."Posting Date");
                Amounts[14] += AppliedAmount;
                RowNo += 1;
            end;
        end;
        if RowNo > InvoiceRow then
            RowNo -= 1;

        Amounts[12] := Amounts[14];
        Amounts[17] := OriginalPayable - Amounts[12] - Amounts[13];
        InvoiceCount += 1;
        PutCell(InvoiceRow, 1, Format(InvoiceCount), false, ExcelBuffer."Cell Type"::Number, '0');
        if Invoice."Vendor Invoice No." = '' then
            PutText(InvoiceRow, 2, Invoice."No.", false)
        else
            PutText(InvoiceRow, 2, Invoice."Vendor Invoice No.", false);
        PutDate(InvoiceRow, 3, Invoice."Document Date");
        for ColumnNo := 4 to 13 do begin
            PutAmount(InvoiceRow, ColumnNo, Amounts[ColumnNo], false);
            Totals[ColumnNo] += Amounts[ColumnNo];
        end;
        PutAmount(InvoiceRow, 17, Amounts[17], false);
        Totals[14] += Amounts[14];
        Totals[17] += Amounts[17];
    end;

    local procedure FindInvoiceEntry(Invoice: Record "Purch. Inv. Header"; var InvoiceEntry: Record "Vendor Ledger Entry"): Boolean
    begin
        if Invoice."Vendor Ledger Entry No." <> 0 then
            exit(InvoiceEntry.Get(Invoice."Vendor Ledger Entry No."));
        InvoiceEntry.SetRange("Vendor No.", Invoice."Pay-to Vendor No.");
        InvoiceEntry.SetRange("Document Type", InvoiceEntry."Document Type"::Invoice);
        InvoiceEntry.SetRange("Document No.", Invoice."No.");
        InvoiceEntry.SetRange("Posting Date", Invoice."Posting Date");
        exit(InvoiceEntry.FindFirst());
    end;

    local procedure IsApplicationActive(Detail: Record "Detailed Vendor Ledg. Entry"): Boolean
    var
        LinkedDetail: Record "Detailed Vendor Ledg. Entry";
    begin
        if not Detail.Unapplied then
            exit(true);
        // The original points forward to the unapplication, which points back to the original.
        if Detail."Unapplied by Entry No." <= Detail."Entry No." then
            exit(false);
        if not LinkedDetail.Get(Detail."Unapplied by Entry No.") then
            exit(false);
        exit(LinkedDetail."Posting Date" > AsOfDate);
    end;

    local procedure CollectPayment(Detail: Record "Detailed Vendor Ledg. Entry"; var PaymentAmounts: Dictionary of [Integer, Decimal]; var ProcessedDetails: Dictionary of [Integer, Boolean])
    var
        Counterpart: Record "Detailed Vendor Ledg. Entry";
    begin
        if Detail."Applied Vend. Ledger Entry No." = 0 then
            exit;
        if Detail."Applied Vend. Ledger Entry No." <> Detail."Vendor Ledger Entry No." then begin
            AddPayment(Detail."Applied Vend. Ledger Entry No.", Detail."Amount (LCY)", PaymentAmounts);
            exit;
        end;

        // An applying invoice points to itself. Read the payment sides of the same application.
        Counterpart.SetCurrentKey("Applied Vend. Ledger Entry No.", "Entry Type");
        Counterpart.SetRange("Applied Vend. Ledger Entry No.", Detail."Vendor Ledger Entry No.");
        Counterpart.SetRange("Entry Type", Counterpart."Entry Type"::Application);
        Counterpart.SetRange("Vendor No.", Detail."Vendor No.");
        Counterpart.SetFilter("Vendor Ledger Entry No.", '<>%1', Detail."Vendor Ledger Entry No.");
        Counterpart.SetRange("Posting Date", Detail."Posting Date");
        if Detail."Transaction No." <> 0 then
            Counterpart.SetRange("Transaction No.", Detail."Transaction No.")
        else
            Counterpart.SetRange("Application No.", Detail."Application No.");
        if Counterpart.FindSet() then
            repeat
                if not ProcessedDetails.ContainsKey(Counterpart."Entry No.") then
                    if IsApplicationActive(Counterpart) then begin
                        AddPayment(Counterpart."Vendor Ledger Entry No.", -Counterpart."Amount (LCY)", PaymentAmounts);
                        ProcessedDetails.Add(Counterpart."Entry No.", true);
                    end;
            until Counterpart.Next() = 0;
    end;

    local procedure AddPayment(PaymentEntryNo: Integer; Amount: Decimal; var PaymentAmounts: Dictionary of [Integer, Decimal])
    var
        PaymentEntry: Record "Vendor Ledger Entry";
    begin
        if not PaymentEntry.Get(PaymentEntryNo) then
            exit;
        if (PaymentEntry."Document Type" <> PaymentEntry."Document Type"::Payment) or
           (PaymentEntry."Posting Date" > AsOfDate)
        then
            exit;
        if PaymentAmounts.ContainsKey(PaymentEntryNo) then
            PaymentAmounts.Set(PaymentEntryNo, PaymentAmounts.Get(PaymentEntryNo) + Amount)
        else
            PaymentAmounts.Add(PaymentEntryNo, Amount);
    end;

    local procedure GetGST(InvoiceEntry: Record "Vendor Ledger Entry"; var Amounts: array[17] of Decimal)
    var
        GSTEntry: Record "Detailed GST Ledger Entry";
        GSTAmount: Decimal;
    begin
        GSTEntry.SetRange("Transaction Type", GSTEntry."Transaction Type"::Purchase);
        GSTEntry.SetRange("Entry Type", GSTEntry."Entry Type"::"Initial Entry");
        GSTEntry.SetRange("Document Type", GSTEntry."Document Type"::Invoice);
        GSTEntry.SetRange("Document No.", InvoiceEntry."Document No.");
        GSTEntry.SetRange("Posting Date", InvoiceEntry."Posting Date");
        GSTEntry.SetRange("Reverse Charge", false);
        GSTEntry.SetRange("Reversed Entry No.", 0);
        if GSTEntry.FindSet() then
            repeat
                GSTAmount := Abs(GSTEntry."GST Amount");
                Amounts[8] += GSTAmount;
                case GSTEntry."GST Component Code" of
                    'CGST':
                        Amounts[5] += GSTAmount;
                    'SGST', 'UTGST':
                        Amounts[6] += GSTAmount;
                    'IGST':
                        Amounts[7] += GSTAmount;
                end;
            until GSTEntry.Next() = 0;
    end;

    local procedure GetTDS(InvoiceEntry: Record "Vendor Ledger Entry"): Decimal
    var
        TDSEntry: Record "TDS Entry";
        TDSAmount: Decimal;
    begin
        TDSEntry.SetRange("Document Type", TDSEntry."Document Type"::Invoice);
        TDSEntry.SetRange("Document No.", InvoiceEntry."Document No.");
        TDSEntry.SetRange("Party Code", InvoiceEntry."Vendor No.");
        TDSEntry.SetRange("Posting Date", InvoiceEntry."Posting Date");
        if TDSEntry.FindSet() then
            repeat
                TDSAmount += TDSEntry."TDS Amount" + TDSEntry."Surcharge Amount" +
                    TDSEntry."eCESS Amount" + TDSEntry."SHE Cess Amount";
            until TDSEntry.Next() = 0;
        exit(TDSAmount);
    end;

    local procedure WriteTotals()
    var
        ColumnNo: Integer;
    begin
        PutText(9, 2, 'TOTAL', true);
        for ColumnNo := 4 to 14 do
            PutAmount(9, ColumnNo, Totals[ColumnNo], true);
        PutAmount(9, 17, Totals[17], true);

        PutText(1, 12, 'Outstanding balance', true);
        PutAmount(1, 14, Totals[13], true);
        PutText(2, 12, 'Payment lines vs Amount Paid', true);
        PutPaymentCheck();
        PutText(3, 12, 'GST/TDS vs vendor ledger', true);
        PutText(3, 14, CheckStatus(InvoiceMismatch), true);
    end;

    local procedure PutPaymentCheck()
    begin
        PutText(2, 14, '', true);
        ExcelBuffer.SetFormula(StrSubstNo('IF(ROUND(SUM(N10:N%1)-SUM(L10:L%1),2)=0,"OK","CHECK")', RowNo));
        ExcelBuffer.Modify();
    end;

    local procedure CheckStatus(HasDifference: Boolean): Text
    begin
        if HasDifference then
            exit('CHECK');
        exit('OK');
    end;

    local procedure PutText(RowIndex: Integer; ColumnIndex: Integer; Value: Text; Bold: Boolean)
    begin
        PutCell(RowIndex, ColumnIndex, Value, Bold, ExcelBuffer."Cell Type"::Text, '');
    end;

    local procedure PutAmount(RowIndex: Integer; ColumnIndex: Integer; Value: Decimal; Bold: Boolean)
    begin
        PutCell(RowIndex, ColumnIndex, Format(Value), Bold, ExcelBuffer."Cell Type"::Number, '#,##0.00;[Red](#,##0.00);"-"');
    end;

    local procedure PutDate(RowIndex: Integer; ColumnIndex: Integer; Value: Date)
    begin
        if Value <> 0D then
            PutCell(RowIndex, ColumnIndex, Format(Value), false, ExcelBuffer."Cell Type"::Date, 'dd-mm-yyyy');
    end;

    local procedure PutCell(RowIndex: Integer; ColumnIndex: Integer; Value: Text; Bold: Boolean; CellType: Option; NumberFormat: Text[30])
    begin
        ExcelBuffer.Init();
        ExcelBuffer.Validate("Row No.", RowIndex);
        ExcelBuffer.Validate("Column No.", ColumnIndex);
        ExcelBuffer."Cell Value as Text" := CopyStr(Value, 1, MaxStrLen(ExcelBuffer."Cell Value as Text"));
        ExcelBuffer.Bold := Bold;
        ExcelBuffer."Cell Type" := CellType;
        ExcelBuffer.NumberFormat := NumberFormat;
        ExcelBuffer.Insert();
    end;
}
