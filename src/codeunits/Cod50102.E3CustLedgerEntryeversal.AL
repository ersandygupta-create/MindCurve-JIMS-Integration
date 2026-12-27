codeunit 50191 "Cust. Ledger Reversal "
{
    procedure ReverseByDocumentNo(DocNo: Code[20]; CustomerNo: Code[20]): Integer
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        TempEntriesToReverse: Record "Cust. Ledger Entry" temporary;
        EntryToReverse: Record "Cust. Ledger Entry";
        ReversedCount: Integer;
    begin
        if DocNo = '' then
            Error('Document No. must not be blank.');

        CustLedgerEntry.Reset();
        CustLedgerEntry.SetCurrentKey("Document No.");
        CustLedgerEntry.SetRange("Document No.", DocNo);
        CustLedgerEntry.SetRange(Reversed, false);
        if CustomerNo <> '' then
            CustLedgerEntry.SetRange("Customer No.", CustomerNo);

        if not CustLedgerEntry.FindSet() then
            exit(0);

        repeat
            TempEntriesToReverse := CustLedgerEntry;
            if TempEntriesToReverse.Insert() then;
        until CustLedgerEntry.Next() = 0;

        ReversedCount := 0;
        TempEntriesToReverse.Reset();
        if TempEntriesToReverse.FindSet() then
            repeat
                if EntryToReverse.Get(TempEntriesToReverse."Entry No.") and (not EntryToReverse.Reversed) then begin
                    ReverseCustLedgerEntrySilent(EntryToReverse);
                    ReversedCount += 1;
                end;
            until TempEntriesToReverse.Next() = 0;

        exit(ReversedCount);
    end;

    procedure ReverseCustLedgerEntrySilent(CustLedgerEntry: Record "Cust. Ledger Entry")
    var
        TempReversalEntry: Record "Reversal Entry" temporary;
        ReversalPost: Codeunit "Reversal-Post";
        NextLineNo: Integer;
    begin
        CustLedgerEntry.TestField("Transaction No.");
        if CustLedgerEntry.Reversed then
            Error('Customer Ledger Entry %1 is already reversed.', CustLedgerEntry."Entry No.");

        BuildReversalBufferFromTransaction(CustLedgerEntry."Transaction No.", TempReversalEntry, NextLineNo);

        if TempReversalEntry.IsEmpty() then
            Error(
                'No reversible entries found for Document No. %1, Transaction No. %2.',
                CustLedgerEntry."Document No.",
                CustLedgerEntry."Transaction No.");

        Commit();

        TempReversalEntry.Reset();
        TempReversalEntry.SetCurrentKey("Document No.", "Posting Date", "Entry Type", "Entry No.");
        ReversalPost.SetPrint(false);
        ReversalPost.SetHideDialog(true);
        ReversalPost.Run(TempReversalEntry);
    end;

    local procedure BuildReversalBufferFromTransaction(
        TransactionNo: Integer;
        var TempReversalEntry: Record "Reversal Entry" temporary;
        var NextLineNo: Integer)
    var
        GLEntry: Record "G/L Entry";
        CustLedgEntry: Record "Cust. Ledger Entry";
        CustLedgEntry2: Record "Cust. Ledger Entry";
        DtldCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
        BankAccLedgEntry: Record "Bank Account Ledger Entry";
    begin
        TempReversalEntry.Reset();
        TempReversalEntry.DeleteAll();
        NextLineNo := 0;

        // 1. G/L Entries
        GLEntry.Reset();
        GLEntry.SetCurrentKey("Transaction No.");
        GLEntry.SetRange("Transaction No.", TransactionNo);
        if GLEntry.FindSet() then
            repeat
                if GLEntry.Reversed then
                    Error('Transaction No. %1 has already been reversed (G/L Entry %2).', TransactionNo, GLEntry."Entry No.");

                NextLineNo += 1;
                TempReversalEntry.Init();
                TempReversalEntry."Line No." := NextLineNo;
                TempReversalEntry."Entry No." := GLEntry."Entry No.";
                TempReversalEntry."Reversal Type" := TempReversalEntry."Reversal Type"::Transaction;
                TempReversalEntry."Account No." := GLEntry."G/L Account No.";
                TempReversalEntry."Posting Date" := GLEntry."Posting Date";
                TempReversalEntry."Document Type" := GLEntry."Document Type";
                TempReversalEntry."Document No." := GLEntry."Document No.";
                TempReversalEntry."Entry Type" := TempReversalEntry."Entry Type"::"G/L Account";
                TempReversalEntry.Description := GLEntry.Description;
                TempReversalEntry."Currency Code" := '';
                TempReversalEntry.Amount := GLEntry.Amount;
                TempReversalEntry."Debit Amount" := GLEntry."Debit Amount";
                TempReversalEntry."Credit Amount" := GLEntry."Credit Amount";
                TempReversalEntry."Journal Batch Name" := GLEntry."Journal Batch Name";
                TempReversalEntry."Bal. Account Type" := GLEntry."Bal. Account Type";
                TempReversalEntry."Bal. Account No." := GLEntry."Bal. Account No.";
                TempReversalEntry.Insert();
            until GLEntry.Next() = 0;

        // 2. Customer Ledger Entries (check for unreversed applications)
        CustLedgEntry.Reset();
        CustLedgEntry.SetCurrentKey("Transaction No.");
        CustLedgEntry.SetRange("Transaction No.", TransactionNo);
        if CustLedgEntry.FindSet() then
            repeat
                if CustLedgEntry.Reversed then
                    Error('Customer Ledger Entry %1 is already reversed.', CustLedgEntry."Entry No.");

                DtldCustLedgEntry.Reset();
                DtldCustLedgEntry.SetCurrentKey("Cust. Ledger Entry No.");
                DtldCustLedgEntry.SetRange("Cust. Ledger Entry No.", CustLedgEntry."Entry No.");
                DtldCustLedgEntry.SetRange("Entry Type", DtldCustLedgEntry."Entry Type"::Application);
                DtldCustLedgEntry.SetRange(Unapplied, false);
                if not DtldCustLedgEntry.IsEmpty() then
                    Error('Customer Ledger Entry %1 has applications and cannot be reversed automatically.', CustLedgEntry."Entry No.");

                CustLedgEntry2.Reset();
                CustLedgEntry2.SetCurrentKey("Closed by Entry No.");
                CustLedgEntry2.SetRange("Closed by Entry No.", CustLedgEntry."Entry No.");
                if not CustLedgEntry2.IsEmpty() then
                    Error('Customer Ledger Entry %1 is closed by another entry.', CustLedgEntry."Entry No.");

                NextLineNo += 1;
                TempReversalEntry.Init();
                TempReversalEntry."Line No." := NextLineNo;
                TempReversalEntry."Entry No." := CustLedgEntry."Entry No.";
                TempReversalEntry."Reversal Type" := TempReversalEntry."Reversal Type"::Transaction;
                TempReversalEntry."Account No." := CustLedgEntry."Customer No.";
                TempReversalEntry."Posting Date" := CustLedgEntry."Posting Date";
                TempReversalEntry."Document Type" := CustLedgEntry."Document Type";
                TempReversalEntry."Document No." := CustLedgEntry."Document No.";
                TempReversalEntry."Entry Type" := TempReversalEntry."Entry Type"::Customer;
                TempReversalEntry.Description := CustLedgEntry.Description;
                TempReversalEntry."Currency Code" := CustLedgEntry."Currency Code";
                CustLedgEntry.CalcFields(Amount, "Debit Amount", "Credit Amount", "Amount (LCY)");
                TempReversalEntry.Amount := CustLedgEntry.Amount;
                TempReversalEntry."Debit Amount" := CustLedgEntry."Debit Amount";
                TempReversalEntry."Credit Amount" := CustLedgEntry."Credit Amount";
                TempReversalEntry."Journal Batch Name" := CustLedgEntry."Journal Batch Name";
                TempReversalEntry.Insert();
            until CustLedgEntry.Next() = 0;

        // 3. Bank Account Ledger Entries (if present on this transaction)
        BankAccLedgEntry.Reset();
        BankAccLedgEntry.SetCurrentKey("Transaction No.");
        BankAccLedgEntry.SetRange("Transaction No.", TransactionNo);
        if BankAccLedgEntry.FindSet() then
            repeat
                if BankAccLedgEntry.Reversed then
                    Error('Bank Account Ledger Entry %1 is already reversed.', BankAccLedgEntry."Entry No.");

                NextLineNo += 1;
                TempReversalEntry.Init();
                TempReversalEntry."Line No." := NextLineNo;
                TempReversalEntry."Entry No." := BankAccLedgEntry."Entry No.";
                TempReversalEntry."Reversal Type" := TempReversalEntry."Reversal Type"::Transaction;
                TempReversalEntry."Account No." := BankAccLedgEntry."Bank Account No.";
                TempReversalEntry."Posting Date" := BankAccLedgEntry."Posting Date";
                TempReversalEntry."Document Type" := BankAccLedgEntry."Document Type";
                TempReversalEntry."Document No." := BankAccLedgEntry."Document No.";
                TempReversalEntry."Entry Type" := TempReversalEntry."Entry Type"::"Bank Account";
                TempReversalEntry.Description := BankAccLedgEntry.Description;
                TempReversalEntry."Currency Code" := BankAccLedgEntry."Currency Code";
                TempReversalEntry.Amount := BankAccLedgEntry.Amount;
                TempReversalEntry."Debit Amount" := BankAccLedgEntry."Debit Amount";
                TempReversalEntry."Credit Amount" := BankAccLedgEntry."Credit Amount";
                TempReversalEntry."Journal Batch Name" := BankAccLedgEntry."Journal Batch Name";
                TempReversalEntry.Insert();
            until BankAccLedgEntry.Next() = 0;
    end;
}
