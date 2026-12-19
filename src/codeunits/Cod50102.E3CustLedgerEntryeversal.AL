codeunit 50191 "Cust. Ledger Reversal Mgt."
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
                if EntryToReverse.Get(TempEntriesToReverse."Entry No.") then begin
                    ReverseCustLedgerEntrySilent(EntryToReverse);
                    ReversedCount += 1;
                end;
            until TempEntriesToReverse.Next() = 0;

        exit(ReversedCount);
    end;

    procedure ReverseCustLedgerEntrySilent(CustLedgerEntry: Record "Cust. Ledger Entry")
    var
        ReversalEntry: Record "Reversal Entry";
        TempReversalEntry: Record "Reversal Entry" temporary;
        ReversalSilentContext: Codeunit "E3 Reversal Silent Context";
        ReversalPost: Codeunit "Reversal-Post";
    begin
        CustLedgerEntry.TestField("Transaction No.");

        Commit();

        ReversalSilentContext.ClearCapturedEntries();
        ReversalSilentContext.SetSilentMode(true);

        ReversalEntry.ReverseTransaction(CustLedgerEntry."Transaction No.");

        if not ReversalSilentContext.HasCapturedEntries() then begin
            ResetContext(ReversalSilentContext);
            Error(
                'No reversal entries were captured for Document No. %1, Transaction No. %2. Verify OnBeforeReverseEntries/OnAfterInsertReversalEntry event bindings in BC 29.1 symbols.',
                CustLedgerEntry."Document No.",
                CustLedgerEntry."Transaction No.");
        end;

        ReversalSilentContext.GetCapturedEntries(TempReversalEntry);
        ResetContext(ReversalSilentContext);

        if TempReversalEntry.IsEmpty() then
            Error('Captured reversal set is empty for Transaction No. %1.', CustLedgerEntry."Transaction No.");

        TempReversalEntry.Reset();
        TempReversalEntry.SetCurrentKey("Document No.", "Posting Date", "Entry Type", "Entry No.");
        ReversalPost.SetPrint(false);
        ReversalPost.SetHideDialog(true);
        ReversalPost.Run(TempReversalEntry);
    end;

    local procedure ResetContext(var ReversalSilentContext: Codeunit "E3 Reversal Silent Context")
    begin
        ReversalSilentContext.SetSilentMode(false);
        ReversalSilentContext.ClearCapturedEntries();
    end;
}
