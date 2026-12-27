page 50283 "E3 Ipd Security Refund"
{
    ApplicationArea = All;
    Caption = 'IPD Security Refund';
    PageType = List;
    SourceTable = "E3 IPD Security Refund";
    UsageCategory = Lists;
    Permissions = tabledata "G/L Entry" = rm,
                  tabledata "Gen. Journal Line" = rim;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("External Document No."; Rec."External Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the external document number.';
                }
                field("UHID"; Rec."UHID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Unique Health Identification (UHID) of the patient.';
                }
                field("Encounter No."; Rec."Encounter No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the encounter number.';
                }
                field("Patient Name"; Rec."Patient Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the patient.';
                }
                field("Total"; Rec."Total")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the difference amount between invoice and settlement entries.';
                }
                field("Account Type"; Rec."Account Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of account.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ToolTip = 'BU Code';
                    ApplicationArea = All;
                }
                field("Account No."; Rec."Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the account number.';
                }
                field("Balance Account Type"; Rec."Balance Account Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the balancing account type.';
                }
                field("Balance Account No."; Rec."Balance Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the balancing account number.';
                }
                field("Pt. Account No."; Rec."Pt. Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the patient bank account number.';
                }
                field("IFSC Code"; Rec."IFSC Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the IFSC code for the patient bank account.';
                }
                field("Refund Created"; Rec."Refund Created")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether a refund payment voucher has already been created.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(FillRefundEntries)
            {
                ApplicationArea = All;
                Caption = 'Fill Refund Entries';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;
                Image = GetEntries;
                ToolTip = 'Populates refund entries from G/L invoice and settlement entries for the configured G/L account.';

                trigger OnAction()
                begin
                    FillRefundEntriesFromGLEntry();
                end;
            }
            action(CreateBankPaymentVoucher)
            {
                ApplicationArea = All;
                Caption = 'Create Bank Payment Voucher';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                PromotedOnly = true;
                Image = Payment;
                ToolTip = 'Creates bank payment voucher lines in the General Journal for selected refund entries where refund is not yet created.';

                trigger OnAction()
                begin
                    CreateBankPaymentVoucherLines();
                end;
            }
        }
    }

    local procedure FillRefundEntriesFromGLEntry()
    var
        GLEntryPairs: Record "G/L Entry";
        GLEntryDocSum: Record "G/L Entry";
        GLEntrySettlementSum: Record "G/L Entry";
        GLEntryMark: Record "G/L Entry";
        RefundEntry: Record "E3 IPD Security Refund";
        SettlementMappingSetup: Record "E3 Settlement Mapping Setup";
        ProcessedPairs: Dictionary of [Text, Boolean];
        PairKey: Text;
        HardcodedGLAccNo: Code[20];
        DocTotal: Decimal;
        SettlementTotal: Decimal;
        DiffAmount: Decimal;
        InsertedCount: Integer;
    begin
        HardcodedGLAccNo := '1121204007';
        InsertedCount := 0;

        SettlementMappingSetup.Get();

        // 1. Collect distinct (E3 Encounter No., E3 UHID) pairs
        GLEntryPairs.Reset();
        GLEntryPairs.SetCurrentKey("G/L Account No.", "E3 Encounter No.", "E3 UHID");
        GLEntryPairs.SetRange("G/L Account No.", HardcodedGLAccNo);
        GLEntryPairs.SetRange("IPD Security Refund created", false);
        GLEntryPairs.SetFilter("E3 Encounter No.", '<>%1', '');
        GLEntryPairs.SetFilter("E3 UHID", '<>%1', '');
        GLEntryPairs.SetRange("E3 HIS Document Type", 'Settlement');

        if GLEntryPairs.FindSet() then
            repeat
                PairKey := StrSubstNo('%1|%2', GLEntryPairs."E3 Encounter No.", GLEntryPairs."E3 UHID");
                if not ProcessedPairs.ContainsKey(PairKey) then begin
                    ProcessedPairs.Add(PairKey, true);

                    // 2. Sum refund/document entries for this UHID + Encounter No.
                    DocTotal := 0;
                    GLEntryDocSum.Reset();
                    GLEntryDocSum.SetRange("G/L Account No.", HardcodedGLAccNo);
                    GLEntryDocSum.SetRange("E3 Encounter No.", GLEntryPairs."E3 Encounter No.");
                    GLEntryDocSum.SetRange("E3 UHID", GLEntryPairs."E3 UHID");
                    GLEntryDocSum.SetRange("E3 HIS Document Type", SettlementMappingSetup."Security Refund Document Type");
                    if GLEntryDocSum.FindSet() then
                        repeat
                            DocTotal += GLEntryDocSum.Amount;
                        until GLEntryDocSum.Next() = 0;

                    // 3. Sum Settlement entries; skip pair if none exist
                    SettlementTotal := 0;
                    GLEntrySettlementSum.Reset();
                    GLEntrySettlementSum.SetRange("G/L Account No.", HardcodedGLAccNo);
                    GLEntrySettlementSum.SetRange("E3 Encounter No.", GLEntryPairs."E3 Encounter No.");
                    GLEntrySettlementSum.SetRange("E3 UHID", GLEntryPairs."E3 UHID");
                    GLEntrySettlementSum.SetRange("E3 HIS Document Type", 'Settlement');
                    if GLEntrySettlementSum.FindSet() then begin
                        repeat
                            SettlementTotal += GLEntrySettlementSum.Amount;
                        until GLEntrySettlementSum.Next() = 0;

                        // 4. Net difference and refund entry creation
                        DiffAmount := DocTotal + SettlementTotal;

                        if DiffAmount <> 0 then begin
                            if not RefundEntry.Get(GLEntryPairs."External Document No.", GLEntryPairs."E3 UHID") then begin
                                RefundEntry.Init();
                                RefundEntry."External Document No." := GLEntryPairs."External Document No.";
                                RefundEntry."UHID" := GLEntryPairs."E3 UHID";
                                RefundEntry."Total" := DiffAmount;
                                RefundEntry."Encounter No." := GLEntryPairs."E3 Encounter No.";
                                RefundEntry."Account Type" := RefundEntry."Account Type"::"G/L Account";
                                RefundEntry."Account No." := HardcodedGLAccNo;
                                RefundEntry."Shortcut Dimension 1 Code" := GLEntryPairs."Global Dimension 1 Code";
                                RefundEntry."Patient Name" := GLEntryPairs."E3 Patient Name";
                                RefundEntry."Balance Account Type" := RefundEntry."Balance Account Type"::"Bank Account";
                                RefundEntry.Insert(true);

                                // Mark all matching refund source entries for this pair as processed
                                GLEntryMark.CopyFilters(GLEntryDocSum);
                                if GLEntryMark.FindSet() then
                                    repeat
                                        GLEntryMark."IPD Security Refund created" := true;
                                        GLEntryMark.Modify();
                                    until GLEntryMark.Next() = 0;

                                InsertedCount += 1;
                            end;
                        end;
                    end;
                end;
            until GLEntryPairs.Next() = 0;

        CurrPage.Update(false);
        Message('%1 Security refund entry line(s) inserted.', InsertedCount);
    end;

    local procedure CreateBankPaymentVoucherLines()
    var
        SelectedRefunds: Record "E3 IPD Security Refund";
        RefundToUpdate: Record "E3 IPD Security Refund";
        GenJournalLine: Record "Gen. Journal Line";
        NoSeriesMgt: Codeunit "No. Series";
        JournalTemplateName: Code[10];
        JournalBatchName: Code[10];
        NoSeriesCode: Code[20];
        BU: Code[20];
        DocNo: Code[20];
        NextLineNo: Integer;
        CreatedCount: Integer;
    begin
        GetJournalTemplateAndBatchForLoginBU(JournalTemplateName, JournalBatchName, BU, NoSeriesCode);

        // Copy active filters from the page so all entries shown on the page are processed
        SelectedRefunds.CopyFilters(Rec);
        SelectedRefunds.SetRange("Refund Created", false);
        SelectedRefunds.SetRange("Shortcut Dimension 1 Code", BU);

        if not SelectedRefunds.FindSet() then begin
            Message('No eligible refund entries found on the page (either none visible or Refund Created is already true).');
            exit;
        end;

        NextLineNo := GetNextGenJournalLineNo(JournalTemplateName, JournalBatchName);
        CreatedCount := 0;

        repeat
            if SelectedRefunds."Total" <> 0 then begin
                DocNo := '';
                if NoSeriesCode <> '' then
                    DocNo := NoSeriesMgt.GetNextNo(NoSeriesCode, WorkDate(), true);

                GenJournalLine.Init();
                GenJournalLine."Journal Template Name" := JournalTemplateName;
                GenJournalLine."Journal Batch Name" := JournalBatchName;
                GenJournalLine."Line No." := NextLineNo;
                GenJournalLine.Validate("Posting Date", WorkDate());
                GenJournalLine.Validate("Document Type", GenJournalLine."Document Type"::Payment);
                if DocNo <> '' then
                    GenJournalLine.Validate("Document No.", DocNo);
                GenJournalLine."External Document No." := SelectedRefunds."External Document No.";
                GenJournalLine.Validate("Account Type", SelectedRefunds."Account Type");
                GenJournalLine.Validate("Account No.", SelectedRefunds."Account No.");
                GenJournalLine.Description := CopyStr(
                    StrSubstNo('Refund %1 - %2', SelectedRefunds."UHID", SelectedRefunds."Patient Name"),
                    1,
                    MaxStrLen(GenJournalLine.Description)
                );
                GenJournalLine.Validate(Amount, -1 * SelectedRefunds."Total");
                GenJournalLine.Validate("Bal. Account Type", SelectedRefunds."Balance Account Type");
                if SelectedRefunds."Balance Account No." <> '' then
                    GenJournalLine.Validate("Bal. Account No.", SelectedRefunds."Balance Account No.");
                if BU <> '' then
                    GenJournalLine.Validate("Shortcut Dimension 1 Code", BU);
                GenJournalLine.Insert(true);

                // Mark "Refund Created" = true on the refund record
                RefundToUpdate.Get(SelectedRefunds."External Document No.", SelectedRefunds."UHID");
                RefundToUpdate."Refund Created" := true;
                RefundToUpdate.Modify();

                NextLineNo += 10000;
                CreatedCount += 1;
            end;
        until SelectedRefunds.Next() = 0;

        CurrPage.Update(false);
        Message('%1 bank payment voucher line(s) created in batch %2 (%3).', CreatedCount, JournalBatchName, JournalTemplateName);
    end;

    local procedure GetJournalTemplateAndBatchForLoginBU(var TemplateName: Code[10]; var BatchName: Code[10]; var BU: Code[20]; var NoSeriesCode: Code[20])
    var
        UserSetup: Record "User Setup";
        RefundSetup: Record 80;
        GenJnlTemplate: Record "Gen. Journal Template";
        GenJnlBatch: Record "Gen. Journal Batch";
    begin
        if not UserSetup.Get(UserId) then
            Error('User Setup is not configured for user %1.', UserId);

        if UserSetup."EDC Security Center Filter" = '' then
            Error('Business Unit Code is not assigned to user %1 in User Setup.', UserId);

        RefundSetup.Reset();
        RefundSetup.SetRange("EDC Security Center Code", UserSetup."EDC Security Center Filter");
        if not RefundSetup.Find('-') then
            Error('Refund setup is not configured for Business Unit %1.', UserSetup."EDC Security Center Filter");

        TemplateName := RefundSetup.Name;
        BatchName := 'DEFAULT';
        BU := UserSetup."EDC Security Center Filter";

        if TemplateName = '' then
            Error('Payment Journal Template is blank for Business Unit %1.', UserSetup."EDC Security Center Filter");

        if BatchName = '' then
            Error('Payment Journal Batch is blank for Business Unit %1.', UserSetup."EDC Security Center Filter");

        if not GenJnlTemplate.Get(TemplateName) then
            Error('General Journal Template %1 does not exist.', TemplateName);

        if not GenJnlBatch.Get(TemplateName, BatchName) then
            Error('General Journal Batch %1 does not exist under template %2.', BatchName, TemplateName);

        // Prefer batch No. Series; fall back to template No. Series if batch No. Series is empty
        if GenJnlBatch."No. Series" <> '' then
            NoSeriesCode := GenJnlBatch."No. Series"
        else
            NoSeriesCode := GenJnlTemplate."No. Series";

        if NoSeriesCode = '' then
            Error('No. Series is not configured on General Journal Template %1 or Batch %2.', TemplateName, BatchName);
    end;

    local procedure GetNextGenJournalLineNo(TemplateName: Code[10]; BatchName: Code[10]): Integer
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin
        GenJournalLine.Reset();
        GenJournalLine.SetRange("Journal Template Name", TemplateName);
        GenJournalLine.SetRange("Journal Batch Name", BatchName);
        if GenJournalLine.FindLast() then
            exit(GenJournalLine."Line No." + 10000);
        exit(10000);
    end;
}