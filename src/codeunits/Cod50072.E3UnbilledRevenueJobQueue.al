codeunit 50072 "E3 Unbilled Revenue Job Queue"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    var
        RevenueSetupLine: Record "E3 HIS Integration Setup Line";
        JournalBatch: Record "Gen. Journal Batch";
        UnbilledBatchName: Label 'UNBILLED', Locked = true;
        RevenueSetupMissingErr: Label 'Configure the Revenue journal template in HIS Integration Setup.';
    begin
        if not IntegrationSetup.Get() then
            exit;
        if not (IntegrationSetup."Integration Enabled" and IntegrationSetup."Revenue Creation Enabled") then
            exit;

        RevenueSetupLine.SetRange(Type, RevenueSetupLine.Type::Revenue);
        if not RevenueSetupLine.FindFirst() then
            Error(RevenueSetupMissingErr);
        RevenueSetupLine.TestField("General Journal Template Code");

        JournalBatch.Get(RevenueSetupLine."General Journal Template Code", UnbilledBatchName);
        CreateAndPostUnbilledRevenue(JournalBatch);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure CreateAndPostUnbilledRevenue(JournalBatch: Record "Gen. Journal Batch")
    var
        SetupLine: Record "E3 HIS Integration Setup Line";
        JournalLine: Record "Gen. Journal Line";
        PostBatch: Codeunit "Gen. Jnl.-Post Batch";
        SharedBatchErr: Label 'Journal batch %1 in template %2 is assigned in HIS Integration Setup. Select a dedicated unbilled revenue batch.';
        BatchNotEmptyErr: Label 'Journal batch %1 in template %2 already contains lines. Select an empty batch for automatic unbilled revenue posting.';
        LinesRemainingErr: Label 'Unbilled revenue posting left lines in journal batch %1 in template %2.';
    begin
        CheckUnbilledRevenueSetup();
        SetupLine.SetRange("General Journal Template Code", JournalBatch."Journal Template Name");
        SetupLine.SetRange("General Journal Batch Code", JournalBatch.Name);
        if not SetupLine.IsEmpty() then
            Error(SharedBatchErr, JournalBatch.Name, JournalBatch."Journal Template Name");

        JournalLine.LockTable();
        JournalLine.SetRange("Journal Template Name", JournalBatch."Journal Template Name");
        JournalLine.SetRange("Journal Batch Name", JournalBatch.Name);
        if not JournalLine.IsEmpty() then
            Error(BatchNotEmptyErr, JournalBatch.Name, JournalBatch."Journal Template Name");

        DedicatedBatch := JournalBatch;
        CreateUnbilledJournalLines();
        if not JournalLine.FindFirst() then
            exit;

        PostBatch.SetSuppressCommit(true);
        PostBatch.Run(JournalLine);
        JournalLine.Reset();
        JournalLine.SetRange("Journal Template Name", JournalBatch."Journal Template Name");
        JournalLine.SetRange("Journal Batch Name", JournalBatch.Name);
        if not JournalLine.IsEmpty() then
            Error(LinesRemainingErr, JournalBatch.Name, JournalBatch."Journal Template Name");
    end;

    local procedure CheckUnbilledRevenueSetup()
    begin
        IntegrationSetup.Get();
        IntegrationSetup.TestField("Integration Enabled", true);
        IntegrationSetup.TestField("Revenue Creation Enabled", true);
        IntegrationSetup.TestField("Vendor Gen. Bus. Posting Group");
        IntegrationSetup.TestField("Custom Gen. Bus. Posting Group");
    end;

    local procedure CreateUnbilledJournalLines()
    var
        GenJournalLine: Record "Gen. Journal Line";
        CreditMapping: Record "E3 HIS GL Accounts Mapping";
        DebitMapping: Record "E3 HIS GL Accounts Mapping";
        FirstLineNo: Integer;
        LastLineNo: Integer;
        AddOnDiscount: Decimal;
        CreditSetupMissingErr: Label 'Unbilled credit setup not found for service item code %1.';
        DebitSetupMissingErr: Label 'Unbilled debit setup not found for service type %1.';
    begin
        GenJournalLine.LockTable();
        GenJournalLine.SetRange("Journal Template Name", DedicatedBatch."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", DedicatedBatch.Name);
        FirstLineNo := 10000;
        if GenJournalLine.FindLast() then
            FirstLineNo := GenJournalLine."Line No.";
        LastLineNo := FirstLineNo;

        UnBilledEntries.Reset();
        UnBilledEntries.SetRange(Created, false);
        if UnBilledEntries.FindSet(true) then
            repeat
                if (UnBilledEntries."Gross Amount" <> 0) or
                   (UnBilledEntries."AddOn Discount" <> 0)
                then begin
                    CreditMapping.SetRange(Type, CreditMapping.Type::UnBilledRevenueCr);
                    CreditMapping.SetRange("MOP Code", UnBilledEntries."Service Item Code");
                    if not CreditMapping.FindFirst() then
                        Error(CreditSetupMissingErr, UnBilledEntries."Service Item Code");

                    AddOnDiscount := 0;
                    if CreditMapping."Discount G/L Account" <> '' then
                        AddOnDiscount := UnBilledEntries."AddOn Discount";

                    if (UnBilledEntries."Gross Amount" <> 0) or (AddOnDiscount <> 0) then begin
                        DebitMapping.SetRange(Type, DebitMapping.Type::UnBilledRevenueDr);
                        DebitMapping.SetRange("MOP Code", UnBilledEntries."Service Type");
                        if not DebitMapping.FindFirst() then
                            Error(DebitSetupMissingErr, UnBilledEntries."Service Type");

                        AddUnbilledJournalAmount(DebitMapping."Account Type", DebitMapping."Account No.",
                            UnBilledEntries."Gross Amount", FirstLineNo, LastLineNo);
                        AddUnbilledJournalAmount(CreditMapping."Account Type", CreditMapping."Account No.",
                            -(UnBilledEntries."Gross Amount" + AddOnDiscount), FirstLineNo, LastLineNo);
                        AddUnbilledJournalAmount(CreditMapping."Account Type"::"G/L Account",
                            CreditMapping."Discount G/L Account", AddOnDiscount, FirstLineNo, LastLineNo);

                        UnBilledEntries."Created By" := UserId();
                        UnBilledEntries."Created Date Time" := CurrentDateTime();
                        UnBilledEntries.Created := true;
                        UnBilledEntries.Modify();
                    end;
                end;
            until UnBilledEntries.Next() = 0;
    end;

    local procedure AddUnbilledJournalAmount(AccountType: Enum "Gen. Journal Account Type"; AccountNo: Code[20]; LineAmount: Decimal; FirstLineNo: Integer; var LastLineNo: Integer)
    var
        JournalLine: Record "Gen. Journal Line";
        GroupedLine: Record "Gen. Journal Line";
        DocumentNo: Text;
        DocumentNoTooLongErr: Label 'Unbilled journal document number %1 exceeds the maximum length of %2 characters.';
    begin
        if LineAmount = 0 then
            exit;

        JournalLine.Init();
        JournalLine.Validate("Journal Template Name", DedicatedBatch."Journal Template Name");
        JournalLine.Validate("Journal Batch Name", DedicatedBatch.Name);
        UnBilledEntries.TestField("Document Date");
        JournalLine.Validate("Posting Date", UnBilledEntries."Document Date");
        DocumentNo := UnBilledEntries."Entry No." + '_' + Format(JournalLine."Posting Date", 0, '<Day,2>');
        if StrLen(DocumentNo) > MaxStrLen(JournalLine."Document No.") then
            Error(DocumentNoTooLongErr, DocumentNo, MaxStrLen(JournalLine."Document No."));
        JournalLine.Validate("Document No.", DocumentNo);
        JournalLine.Validate("Account Type", AccountType);
        JournalLine.Validate("Account No.", AccountNo);
        if UnBilledEntries."Facility ID" <> '' then begin
            JournalLine.Validate("Location Code", UnBilledEntries."Facility ID");
            JournalLine.Validate("Shortcut Dimension 1 Code", UnBilledEntries."Facility ID");
        end;
        if UnBilledEntries."Department Code" <> '' then
            JournalLine.Validate("Shortcut Dimension 2 Code", GetMappedDimension(UnBilledEntries."Department Code"));

        JournalLine.Validate("External Document No.", UnBilledEntries."Reg. No.");
        JournalLine."E3 Encounter No." := UnBilledEntries."Reg. No.";
        JournalLine."E3 UHID" := UnBilledEntries.UHID;
        JournalLine."E3 Patient Name" := UnBilledEntries."Patient Name";
        JournalLine."E3 HIS Document Type" := CopyStr(UnBilledEntries."Service Type", 1, 60);
        JournalLine."E3 Receipt No." := CopyStr(UnBilledEntries."Header ID", 1, 20);
        JournalLine."E3 Transaction Type" := UnBilledEntries."Service Category";

        GroupedLine.SetRange("Journal Template Name", JournalLine."Journal Template Name");
        GroupedLine.SetRange("Journal Batch Name", JournalLine."Journal Batch Name");
        GroupedLine.SetFilter("Line No.", '>%1', FirstLineNo);
        GroupedLine.SetRange("Document No.", JournalLine."Document No.");
        GroupedLine.SetRange("Posting Date", JournalLine."Posting Date");
        GroupedLine.SetRange("Account Type", AccountType);
        GroupedLine.SetRange("Account No.", AccountNo);
        GroupedLine.SetRange("Dimension Set ID", JournalLine."Dimension Set ID");
        GroupedLine.SetRange("Location Code", JournalLine."Location Code");
        GroupedLine.SetRange("E3 Encounter No.", JournalLine."E3 Encounter No.");
        GroupedLine.SetRange("E3 UHID", JournalLine."E3 UHID");
        GroupedLine.SetRange("E3 Patient Name", JournalLine."E3 Patient Name");
        GroupedLine.SetRange("E3 Receipt No.", JournalLine."E3 Receipt No.");
        if GroupedLine.FindFirst() then begin
            if GroupedLine.Amount + LineAmount = 0 then
                GroupedLine.Delete()
            else begin
                if GroupedLine."E3 HIS Document Type" <> JournalLine."E3 HIS Document Type" then
                    Clear(GroupedLine."E3 HIS Document Type");
                if GroupedLine."E3 Transaction Type" <> JournalLine."E3 Transaction Type" then
                    Clear(GroupedLine."E3 Transaction Type");
                GroupedLine.Validate(Amount, GroupedLine.Amount + LineAmount);
                GroupedLine.Modify();
            end;
            exit;
        end;

        LastLineNo += 10000;
        JournalLine."Line No." := LastLineNo;
        JournalLine.Validate(Amount, LineAmount);
        JournalLine.Insert();
    end;

    local procedure GetMappedDimension(HISCCode: Code[20]): Code[20]
    var
        LGeneralLedgerSetup: Record "General Ledger Setup";
        DimensionMapping: Record "E3 HIS GL Accounts Mapping";
    begin
        if HISCCode = '' then
            exit('');

        LGeneralLedgerSetup.Get();

        DimensionMapping.Reset();
        DimensionMapping.SetRange(Type, DimensionMapping.Type::Dimension);
        DimensionMapping.SetRange("Dimension Code", LGeneralLedgerSetup."Global Dimension 2 Code");
        DimensionMapping.SetRange("HIS Code", HISCCode);
        if DimensionMapping.FindFirst() then
            exit(DimensionMapping."Department Code");
    end;

    var
        IntegrationSetup: Record "E3 HIS Integartion Setup";
        DedicatedBatch: Record "Gen. Journal Batch";
        UnBilledEntries: Record "E3 UnBilled Service Revenue";
}
