namespace MyCompany.Finance;

using Microsoft.Finance.GeneralLedger.Journal;
using Microsoft.Finance.GeneralLedger.Posting;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Receivables;

codeunit 50103 "Cust. Ledger Reversal Mgt."
{
    procedure ReverseCustLedgerEntryInBackground(CustLedgerEntryNo: Integer; HideDialog: Boolean)
    var
        CustLedgEntry: Record "Cust. Ledger Entry";
        ReversalDocNo: Code[20];
    begin
        CustLedgEntry.Get(CustLedgerEntryNo);
        ReversalDocNo := CopyStr(StrSubstNo('REV-%1', CustLedgEntry."Entry No."), 1, MaxStrLen(ReversalDocNo));

        ReverseCustLedgerEntryInBackground(
            CustLedgerEntryNo,
            CustLedgEntry."Posting Date",
            ReversalDocNo,
            '',
            HideDialog);
    end;

    procedure ReverseCustLedgerEntryInBackground(
        CustLedgerEntryNo: Integer;
        PostingDate: Date;
        ReversalDocNo: Code[20];
        BalancingGLAccountNo: Code[20];
        HideDialog: Boolean)
    var
        CustLedgEntry: Record "Cust. Ledger Entry";
        Customer: Record Customer;
        CustPostingGroup: Record "Customer Posting Group";
        GenJnlLine: Record "Gen. Journal Line";
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        TargetGLAccountNo: Code[20];
        ReverseAmount: Decimal;
    begin
        CustLedgEntry.Get(CustLedgerEntryNo);
        CustLedgEntry.TestField(Reversed, false);
        CustLedgEntry.TestField("Customer No.");
        CustLedgEntry.CalcFields("Remaining Amount");

        if CustLedgEntry."Remaining Amount" = 0 then
            Error('Customer Ledger Entry %1 has no remaining amount to reverse.', CustLedgEntry."Entry No.");

        if PostingDate = 0D then
            PostingDate := CustLedgEntry."Posting Date";

        if ReversalDocNo = '' then
            ReversalDocNo := CopyStr(StrSubstNo('REV-%1', CustLedgEntry."Entry No."), 1, MaxStrLen(ReversalDocNo));

        Customer.Get(CustLedgEntry."Customer No.");
        CustPostingGroup.Get(Customer."Customer Posting Group");

        if BalancingGLAccountNo <> '' then
            TargetGLAccountNo := BalancingGLAccountNo
        else begin
            CustPostingGroup.TestField("Receivables Account");
            TargetGLAccountNo := CustPostingGroup."Receivables Account";
        end;

        ReverseAmount := -CustLedgEntry."Remaining Amount";

        GenJnlLine.Init();
        GenJnlLine."Posting Date" := PostingDate;
        GenJnlLine."Document No." := ReversalDocNo;
        if CustLedgEntry."Remaining Amount" > 0 then
            GenJnlLine."Document Type" := GenJnlLine."Document Type"::"Credit Memo"
        else
            GenJnlLine."Document Type" := GenJnlLine."Document Type"::Payment;

        GenJnlLine."Account Type" := GenJnlLine."Account Type"::Customer;
        GenJnlLine."Account No." := CustLedgEntry."Customer No.";
        GenJnlLine."Bal. Account Type" := GenJnlLine."Bal. Account Type"::"G/L Account";
        GenJnlLine."Bal. Account No." := TargetGLAccountNo;
        GenJnlLine.Description := CopyStr(
            StrSubstNo('Reversal of Entry %1', CustLedgEntry."Entry No."),
            1,
            MaxStrLen(GenJnlLine.Description));
        GenJnlLine."Currency Code" := CustLedgEntry."Currency Code";
        GenJnlLine.Amount := ReverseAmount;
        GenJnlLine."Dimension Set ID" := CustLedgEntry."Dimension Set ID";

        if CustLedgEntry."Document No." <> '' then begin
            GenJnlLine."Applies-to Doc. Type" := CustLedgEntry."Document Type";
            GenJnlLine."Applies-to Doc. No." := CustLedgEntry."Document No.";
        end;

        GenJnlPostLine.RunWithCheck(GenJnlLine);

        if not HideDialog then
            Message('Posted reversal %1 for Customer Ledger Entry %2.', ReversalDocNo, CustLedgEntry."Entry No.");
    end;
}
