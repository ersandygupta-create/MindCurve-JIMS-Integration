report 50108 "Apply To Oldest Customer Sett"
{
    DefaultLayout = RDLC;
    RDLCLayout = './src/reports/Rpt50108.ApplyToOldestCustEntry.rdlc';
    Caption = 'Apply To Ext. Document No. Customer';
    Permissions = TableData "Cust. Ledger Entry" = rm,
                  TableData "Sales Invoice Line" = rm,
                  TableData "Detailed Cust. Ledg. Entry" = rimd;
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(Customer; Customer)
        {
            RequestFilterFields = "No.", "Application Method", "Customer Posting Group";

            trigger OnPreDataItem()
            begin
                recDCLE.RESET();
                recDCLE.LOCKTABLE();
                if recDCLE.FIND('+') then
                    intDCLEEntryNo := recDCLE."Entry No." + 1
                else
                    intDCLEEntryNo := 1;

                intTotalCustomers := Customer.COUNT();
                intCurrentCustomer := 0;

                if GuiAllowed then begin
                    WindowOpen := true;
                    Window.OPEN(
                        'customers   #####1#/#####2#  \' +
                        '\' +
                        '\' +
                        'customer :  #3###################################################\' +
                        '\' +
                        '\' +
                        'Current Adjustment  ######4#     Total Adjustments  ######5#  \' +
                        '\' +
                        '\' +
                        'Progress  @6@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@',
                        intCurrentCustomer, intTotalCustomers, txtCustomerName, intCurrentRecord, intTotalRecords, intStatus);
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                txtCustomerName := Customer.Name;
                intCurrentCustomer += 1;

                intCurrentRecord := 0;
                intTotalRecords := 0;
                intStatus := 0;

                if blnDeletePrevious then begin
                    recDCLE.RESET();
                    recDCLE.SETCURRENTKEY("Customer No.", "Posting Date", "Entry Type", "Currency Code");
                    recDCLE.SETRANGE("Customer No.", Customer."No.");
                    if DocumentNoFilter <> '' then
                        recDCLE.SETRANGE("Document No.", DocumentNoFilterDCLE);
                    recDCLE.SETFILTER("Entry Type", '<>%1', recDCLE."Entry Type"::"Initial Entry");
                    recDCLE.SETFILTER("Source Code", '<>%1', 'REVERSAL');
                    if not recDCLE.ISEMPTY() then
                        recDCLE.DELETEALL();

                    recCLEWithCreditAmount.RESET();
                    recCLEWithCreditAmount.SETCURRENTKEY("Customer No.", "Due Date", "Currency Code");
                    recCLEWithCreditAmount.SETRANGE("Customer No.", Customer."No.");
                    if DocumentNoFilter <> '' then
                        recCLEWithCreditAmount.SETRANGE(recCLEWithCreditAmount."External Document No.", DocumentNoFilter);
                    recCLEWithCreditAmount.SETRANGE(Reversed, false);
                    recCLEWithCreditAmount.MODIFYALL(Open, true);
                    recCLEWithCreditAmount.MODIFYALL("Closed by Entry No.", 0);
                    recCLEWithCreditAmount.MODIFYALL("Closed at Date", 0D);
                    recCLEWithCreditAmount.MODIFYALL("Closed by Amount", 0);
                    recCLEWithCreditAmount.MODIFYALL("Closed by Amount (LCY)", 0);
                    recCLEWithCreditAmount.MODIFYALL("Closed by Currency Code", '');
                    recCLEWithCreditAmount.MODIFYALL("Closed by Currency Amount", 0);
                end;

                if blnAdjustment then begin
                    recDCLE.LOCKTABLE(true);
                    Customer1.RESET();
                    Customer1.SETRANGE("No.", Customer."No.");
                    if Customer1.FINDFIRST() then begin
                        recCLEWithCreditAmount.RESET();
                        recCLEWithCreditAmount.SETCURRENTKEY("Customer No.", "Due Date", "Currency Code");
                        recCLEWithCreditAmount.SETRANGE("Customer No.", Customer1."No.");
                        if DocumentNoFilter <> '' then
                            recCLEWithCreditAmount.SETRANGE("External Document No.", DocumentNoFilter);
                        recCLEWithCreditAmount.SETRANGE(Reversed, false);
                        if EndDate <> 0D then
                            recCLEWithCreditAmount.SETFILTER("Due Date", '<=%1', EndDate);
                        recCLEWithCreditAmount.CALCFIELDS(Amount, "Remaining Amount");
                        recCLEWithCreditAmount.SETFILTER(Amount, '<0');
                        recCLEWithCreditAmount.SETFILTER("Remaining Amount", '<0');
                        if recCLEWithCreditAmount.FIND('-') then begin
                            intTotalRecords := recCLEWithCreditAmount.COUNT();
                            repeat
                                GetCurrencyFactor(recCLEWithCreditAmount."Due Date", recCLEWithCreditAmount."Currency Code");
                                intCurrentRecord += 1;
                                intStatus := ROUND((intCurrentRecord / intTotalRecords) * 10000, 1);
                                if WindowOpen then
                                    Window.UPDATE();
                                CompanyInformation.GET();

                                recDCLEInitialEntry.RESET();
                                recDCLEInitialEntry.SETCURRENTKEY("Cust. Ledger Entry No.", "Posting Date");
                                recDCLEInitialEntry.SETRANGE("Cust. Ledger Entry No.", recCLEWithCreditAmount."Entry No.");
                                recDCLEInitialEntry.SETFILTER("Source Code", '<>%1', 'REVERSAL');
                                recDCLEInitialEntry.FIND('-');
                                intDVLETransactionNo := recDCLEInitialEntry."Transaction No.";
                                recCLEWithCreditAmount.CALCFIELDS(Amount, "Remaining Amount", "Remaining Amt. (LCY)");
                                if (ABS(recDCLEInitialEntry.Amount) <> ABS(recCLEWithCreditAmount."Remaining Amount")) then begin
                                    decCreditAmountToApply := ABS(recCLEWithCreditAmount."Remaining Amount");
                                    decPmtAmountLCY := ABS(recCLEWithCreditAmount."Remaining Amt. (LCY)");
                                end else begin
                                    decCreditAmountToApply := ABS(recDCLEInitialEntry.Amount);
                                    decPmtAmountLCY := ABS(recDCLEInitialEntry."Amount (LCY)");
                                end;

                                FirstEntry := true;
                                blnApplicationDone := false;

                                decApplicationAmount := 0;
                                decApplicationAmountLCY := 0;

                                while decCreditAmountToApply > 0 do begin
                                    CompanyInformation.GET();

                                    recCLEWithDebitAmount.RESET();
                                    recCLEWithDebitAmount.SETCURRENTKEY("Customer No.", "Due Date", "Currency Code");
                                    recCLEWithDebitAmount.SETRANGE("Customer No.", recCLEWithCreditAmount."Customer No.");
                                    recCLEWithDebitAmount.SETRANGE("External Document No.", recCLEWithCreditAmount."External Document No.");
                                    recCLEWithDebitAmount.SETRANGE(Reversed, false);
                                    recCLEWithDebitAmount.CALCFIELDS(Amount, "Remaining Amount", "Remaining Amt. (LCY)");
                                    if EndDate <> 0D then
                                        recCLEWithDebitAmount.SETFILTER("Due Date", '<=%1', EndDate);
                                    recCLEWithDebitAmount.SETFILTER(Amount, '>0');
                                    recCLEWithDebitAmount.SETFILTER("Remaining Amount", '>0');
                                    if recCLEWithDebitAmount.FIND('-') then begin
                                        blnApplicationDone := true;
                                        repeat
                                            if recCLEWithCreditAmount."Due Date" > recCLEWithDebitAmount."Due Date" then
                                                dtMaxPostingDate := recCLEWithCreditAmount."Due Date"
                                            else
                                                dtMaxPostingDate := recCLEWithDebitAmount."Due Date";

                                            recCLEWithDebitAmount.CALCFIELDS(Amount, "Remaining Amount", "Remaining Amt. (LCY)");
                                            decDebitAmountToBeAdjusted := ABS(recCLEWithDebitAmount."Remaining Amount");
                                            decInvAmountLCY := ABS(recCLEWithDebitAmount."Remaining Amt. (LCY)");
                                            dtPostingDate := recCLEWithDebitAmount."Due Date";

                                            if decCreditAmountToApply <= decDebitAmountToBeAdjusted then begin
                                                decTempAmount := decCreditAmountToApply;
                                                decTempAmountLCY := decPmtAmountLCY;
                                            end else begin
                                                decTempAmount := decDebitAmountToBeAdjusted;
                                                decTempAmountLCY := decInvAmountLCY;
                                            end;

                                            decApplicationAmount += decTempAmount;
                                            decApplicationAmountLCY += decTempAmountLCY;

                                            recDCLE.INIT();
                                            recDCLE."Entry No." := intDCLEEntryNo;
                                            recDCLE."Cust. Ledger Entry No." := recCLEWithDebitAmount."Entry No.";
                                            recDCLE."Entry Type" := recDCLE."Entry Type"::Application;
                                            recDCLE."Posting Date" := dtMaxPostingDate;
                                            recDCLE."Document Type" := recCLEWithDebitAmount."Document Type";
                                            recDCLE."Document No." := recCLEWithDebitAmount."Document No.";
                                            recDCLE.Amount := -decTempAmount;
                                            recDCLE."Amount (LCY)" := -decTempAmountLCY;
                                            recDCLE."Customer No." := recCLEWithCreditAmount."Customer No.";
                                            recDCLE."User ID" := recCLEWithCreditAmount."User ID";
                                            recDCLE."Source Code" := recCLEWithCreditAmount."Source Code";
                                            recDCLE."Transaction No." := intDVLETransactionNo;
                                            recDCLE."Journal Batch Name" := recCLEWithCreditAmount."Journal Batch Name";
                                            recDCLE."Credit Amount" := decTempAmount;
                                            recDCLE."Debit Amount" := 0;
                                            recDCLE."Credit Amount (LCY)" := -decTempAmountLCY;
                                            recDCLE."Debit Amount (LCY)" := 0;
                                            recDCLE."Initial Entry Due Date" := recCLEWithDebitAmount."Due Date";
                                            recDCLE."Initial Entry Global Dim. 1" := recCLEWithDebitAmount."Global Dimension 1 Code";
                                            recDCLE."Initial Entry Global Dim. 2" := recCLEWithDebitAmount."Global Dimension 2 Code";
                                            recDCLE."Initial Document Type" := recCLEWithDebitAmount."Document Type";
                                            recDCLE."Applied Cust. Ledger Entry No." := recCLEWithCreditAmount."Entry No.";
                                            recDCLE."Ledger Entry Amount" := false;
                                            recDCLE.INSERT();

                                            intDCLEEntryNo += 1;

                                            decCreditAmountToApply -= decTempAmount;
                                            decPmtAmountLCY -= decTempAmountLCY;

                                            recCLEWithDebitAmount.CALCFIELDS("Remaining Amount");
                                            if recCLEWithDebitAmount."Remaining Amount" <> 0 then
                                                recCLEWithDebitAmount.Open := true
                                            else begin
                                                recCLEWithDebitAmount.Open := false;
                                                recCLEWithDebitAmount."Closed by Entry No." := recCLEWithCreditAmount."Entry No.";
                                                recCLEWithDebitAmount."Closed at Date" := dtMaxPostingDate;
                                                recCLEWithDebitAmount."Closed by Amount" := decDebitAmountToBeAdjusted;
                                                recCLEWithDebitAmount."Closed by Amount (LCY)" := decInvAmountLCY;
                                                recCLEWithDebitAmount."Closed by Currency Code" := recCLEWithCreditAmount."Currency Code";
                                                recCLEWithDebitAmount."Closed by Currency Amount" := decDebitAmountToBeAdjusted / decCurrencyFactor;
                                            end;
                                            recCLEWithDebitAmount.MODIFY();

                                            recDCLE.INIT();
                                            recDCLE."Entry No." := intDCLEEntryNo;
                                            recDCLE."Cust. Ledger Entry No." := recCLEWithCreditAmount."Entry No.";
                                            recDCLE."Entry Type" := recDCLE."Entry Type"::Application;
                                            recDCLE."Posting Date" := dtMaxPostingDate;
                                            recDCLE."Document Type" := recCLEWithCreditAmount."Document Type";
                                            recDCLE."Document No." := recCLEWithCreditAmount."Document No.";
                                            recDCLE.Amount := decTempAmount;
                                            recDCLE."Amount (LCY)" := decTempAmountLCY;
                                            recDCLE."Customer No." := recCLEWithCreditAmount."Customer No.";
                                            recDCLE."User ID" := recCLEWithCreditAmount."User ID";
                                            recDCLE."Source Code" := recCLEWithCreditAmount."Source Code";
                                            recDCLE."Transaction No." := intDVLETransactionNo;
                                            recDCLE."Journal Batch Name" := recCLEWithCreditAmount."Journal Batch Name";
                                            recDCLE."Credit Amount" := 0;
                                            recDCLE."Debit Amount" := decTempAmount;
                                            recDCLE."Credit Amount (LCY)" := 0;
                                            recDCLE."Debit Amount (LCY)" := decTempAmountLCY;
                                            recDCLE."Initial Entry Due Date" := recCLEWithCreditAmount."Due Date";
                                            recDCLE."Initial Entry Global Dim. 1" := recCLEWithCreditAmount."Global Dimension 1 Code";
                                            recDCLE."Initial Entry Global Dim. 2" := recCLEWithCreditAmount."Global Dimension 2 Code";
                                            recDCLE."Initial Document Type" := recCLEWithCreditAmount."Document Type";
                                            recDCLE."Applied Cust. Ledger Entry No." := recCLEWithDebitAmount."Entry No.";
                                            recDCLE."Ledger Entry Amount" := false;
                                            recDCLE.INSERT();
                                            intDCLEEntryNo += 1;

                                            GetCurrencyFactor(recCLEWithDebitAmount."Due Date", recCLEWithDebitAmount."Currency Code");
                                            recCLEWithCreditAmount.CALCFIELDS("Remaining Amount");
                                            if recCLEWithCreditAmount."Remaining Amount" <> 0 then
                                                recCLEWithCreditAmount.Open := true
                                            else begin
                                                recCLEWithCreditAmount.Open := false;
                                                recCLEWithCreditAmount."Closed by Entry No." := recCLEWithDebitAmount."Entry No.";
                                                recCLEWithCreditAmount."Closed at Date" := recCLEWithDebitAmount."Posting Date";
                                                recCLEWithCreditAmount."Closed by Amount" := decTempAmount;
                                                recCLEWithCreditAmount."Closed by Amount (LCY)" := decTempAmountLCY;
                                                recCLEWithCreditAmount."Closed by Currency Code" := recCLEWithDebitAmount."Currency Code";
                                                recCLEWithCreditAmount."Closed by Currency Amount" := decTempAmount / decCurrencyFactor;
                                            end;
                                            recCLEWithCreditAmount.MODIFY();
                                        until (recCLEWithDebitAmount.NEXT() = 0) or (decCreditAmountToApply <= 0);
                                    end else
                                        decCreditAmountToApply := 0;
                                end;
                            until recCLEWithCreditAmount.NEXT() = 0;
                        end;
                    end;
                end;
            end;

            trigger OnPostDataItem()
            begin
                if WindowOpen then begin
                    Window.CLOSE();
                    WindowOpen := false;
                end;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field("Open All"; blnDeletePrevious)
                {
                    ApplicationArea = All;
                }
                field(Apply; blnAdjustment)
                {
                    ApplicationArea = All;
                }
                field("End Date"; EndDate)
                {
                    ApplicationArea = All;
                }
                field("Document No."; DocumentNoFilter)
                {
                    ApplicationArea = All;
                }
                field("Document No. DCLE"; DocumentNoFilterDCLE)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            CompanyInformation.GET();
        end;
    }

    trigger OnInitReport()
    begin
        blnDeletePrevious := false;
        blnAdjustment := true;
        EndDate := WorkDate();
    end;

    trigger OnPreReport()
    begin
        FirstEntry := false;
        CompanyInformation.GET();
    end;

    var
        recCLEWithDebitAmount: Record "Cust. Ledger Entry";
        recCLEWithCreditAmount: Record "Cust. Ledger Entry";
        decCreditAmountToApply: Decimal;
        decDebitAmountToBeAdjusted: Decimal;
        dtPostingDate: Date;
        recDCLE: Record "Detailed Cust. Ledg. Entry";
        intDCLEEntryNo: Integer;
        recCurrencyExchangeRate: Record "Currency Exchange Rate";
        decAmountNonLCY: Decimal;
        intDVLETransactionNo: Integer;
        recDCLEInitialEntry: Record "Detailed Cust. Ledg. Entry";
        decTempAmount: Decimal;
        decTempAmountLCY: Decimal;
        decPmtAmountLCY: Decimal;
        decInvAmountLCY: Decimal;
        intDebitEntryNo: Integer;
        blnApplicationDone: Boolean;
        decApplicationAmount: Decimal;
        decApplicationAmountLCY: Decimal;
        Window: Dialog;
        WindowOpen: Boolean;
        intCurrentRecord: Integer;
        intStatus: Integer;
        intTotalRecords: Integer;
        intTotalCustomers: Integer;
        intCurrentCustomer: Integer;
        txtCustomerName: Text[100];
        decCurrencyFactor: Decimal;
        blnDeletePrevious: Boolean;
        blnAdjustment: Boolean;
        dtMaxPostingDate: Date;
        EndDate: Date;
        DocumentNoFilter: Code[20];
        DocumentNoFilterDCLE: Code[20];
        FirstEntry: Boolean;
        CustLedgerEntry5: Record "Cust. Ledger Entry";
        Customer1: Record "Customer";
        CompanyInformation: Record "Company Information";

    procedure SetDocumentNo(NewDocumentNo: Code[20])
    begin
        DocumentNoFilter := NewDocumentNo;
    end;

    procedure SetDocumentNoDCLE(NewDocumentNo: Code[20])
    begin
        DocumentNoFilterDCLE := NewDocumentNo;
    end;

    procedure SetUnApply(unapply: Boolean)
    begin
        blnDeletePrevious := unapply;
    end;

    procedure SetApply(apply: Boolean)
    begin
        blnAdjustment := apply;
    end;

    procedure GetCurrencyFactor(PostingDate: Date; CurrencyCode: Code[10])
    begin
        if CurrencyCode = '' then begin
            decCurrencyFactor := 1;
            exit;
        end;

        // recCurrencyExchangeRate.RESET();
        // recCurrencyExchangeRate.SETRANGE("Currency Code", CurrencyCode);
        // recCurrencyExchangeRate.SETFILTER("Starting Date", '<=%1', PostingDate);
        // recCurrencyExchangeRate.FINDLAST();
        decCurrencyFactor := 1;// recCurrencyExchangeRate.ExchangeRate(PostingDate, CurrencyCode);
    end;
}
