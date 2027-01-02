pageextension 50092 "E3 Payment Journal Ext" extends "Payment Journal"
{
    layout
    {
        modify(Amount)
        {
            Editable = IsEditable;
            trigger OnBeforeValidate()
            var
                AdvancePo: Record "Vendor Adv. Pay. Ag. PO";
            begin
                if (Rec."Document No" <> '') then begin
                    AdvancePo.Reset();
                    AdvancePo.SetRange("Document No", rec."Document No");
                    if AdvancePo.Find('-') then begin
                        if rec.Amount > AdvancePo."Remaining Amount" then
                            Error('Amount can not be greater then Remaining amount of Advance document no.');
                    end;
                end;

            end;

            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
            end;
        }
        modify("Amount (LCY)")
        {
            Editable = IsEditable;
            trigger OnBeforeValidate()
            var
                AdvancePo: Record "Vendor Adv. Pay. Ag. PO";
            begin
                if (Rec."Document No" <> '') then begin
                    AdvancePo.Reset();
                    AdvancePo.SetRange("Document No", rec."Document No");
                    if AdvancePo.Find('-') then begin
                        if rec.Amount > AdvancePo."Remaining Amount" then
                            Error('Amount can not be greater then Remaining amount of Advance document no.');
                    end;
                end;

            end;

            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
            end;

        }

        addafter("Cheque No.")
        {
            field("E3 UTR No."; Rec."E3 UTR No.")
            {
                ApplicationArea = All;
                ShowMandatory = true;
                ToolTip = 'Specifies a value UTR field';
            }
            field("E3 Narration"; Rec."E3 Narration")
            {
                ApplicationArea = All;
                Editable = IsEditable;
                ShowMandatory = true;
                ToolTip = 'Specifies a value Narration';
            }
            field("CheckPrinted"; Rec."Check Printed")
            {
                ApplicationArea = All;
                Editable = true;
            }
            field(Status; Rec.Status)
            {
                ApplicationArea = All;
                Editable = false;
                //Visible = false;
                ToolTip = 'Specifies a value status field.';
            }
        }

        addafter("Bal. Account No.")
        {
            field("Purchase Order No."; Rec."Purchase Order No.")
            {
                ApplicationArea = All;
                Editable = IsEditable;
                ToolTip = 'Purchase Order No.';
                Caption = 'Purchase Order No.';
            }

            field("Document No"; Rec."Document No")
            {
                ToolTip = 'Advance Document No.';
                ApplicationArea = All;
                Editable = IsEditable;
                Caption = 'Advance Document No.';
                trigger OnValidate()
                begin
                    if Rec."Document No" <> '' then
                        restrict := true;
                    BeneficiaryNameEnabled := Rec."Document No" = '';
                    CurrPage.Update(false);
                end;
            }
            field("Beneficiary Name"; Rec."Beneficiary Name")
            {
                ToolTip = 'Beneficiary Name';
                ApplicationArea = All;
                Editable = IsEditable;
                Enabled = BeneficiaryNameEnabled;
                //Editable = blnEdit;
            }
            field(VendorDebitBalanceLCY; VendorDebitBalanceLCY)
            {
                ApplicationArea = All;
                Caption = 'Vendor Debit Balance (LCY)';
                AutoFormatType = 1;
                BlankZero = true;
                Editable = false;
                ToolTip = 'Specifies the vendor''s net debit balance in local currency.';
            }
            field(VendorCreditBalanceLCY; VendorCreditBalanceLCY)
            {
                ApplicationArea = All;
                Caption = 'Vendor Credit Balance (LCY)';
                AutoFormatType = 1;
                BlankZero = true;
                Editable = false;
                ToolTip = 'Specifies the vendor''s net credit balance in local currency.';
            }
        }
        modify("Recipient Bank Account")
        {
            Editable = IsEditable;
            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
            end;

        }
        modify("Bal. Account No.")
        {
            Editable = IsEditable;
            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
                UpdateCardPaymentAction();
                CurrPage.Update(false);
            end;
        }
        modify("Bal. Account Type")
        {
            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
            end;
        }
        modify("Account Type")
        {
            Editable = IsEditable;
            trigger OnAfterValidate()
            begin
                if rec."Account Type" = rec."Account Type"::Vendor then
                    blnEdit := false;
                if rec."Account Type" = rec."Account Type"::"G/L Account" then begin
                    blnEdit := true;
                    rec."Beneficiary Name" := '';
                    rec.Modify();
                end;
                UpdateVendorBeneficiaryName();
                UpdateVendorBalance();
                CurrPage.Update(false);

            end;
        }
        modify("Posting Date")
        {
            Editable = IsEditable;
        }
        modify("Document Type")
        {
            Editable = IsEditable;
        }
        modify("Document No.")
        {
            Editable = IsEditable;
        }
        modify("External Document No.")
        {
            Editable = IsEditable;
        }
        modify("Payment Reference")
        {
            Editable = IsEditable;
        }
        modify("Account No.")
        {
            Editable = IsEditable;
            trigger OnAfterValidate()
            begin
                UpdateVendorBalance();
                UpdateVendorBeneficiaryName();
                if Rec."Account Type" <> Rec."Account Type"::Vendor then
                    exit;

                if not Vendor.Get(Rec."Account No.") then
                    exit;

                Rec."Beneficiary Name" := Vendor."Beneficiary Name";
                // if Rec."Recipient Bank Account" = '' then
                //     if Vendor."Preferred Bank Account Code" <> '' then
                //         Rec.Validate("Recipient Bank Account", Vendor."Preferred Bank Account Code");
            end;
        }
        modify(Description)
        {
            Editable = IsEditable;
        }
        modify("Location Code")
        {
            Editable = IsEditable;
        }
        modify("Shortcut Dimension 1 Code")
        {
            Editable = IsEditable;
        }
        modify("Shortcut Dimension 2 Code")
        {
            Editable = IsEditable;
        }
        modify("TDS Section Code")
        {
            Editable = true;
        }
        modify("Posting Group")
        {
            Editable = IsEditable;
        }
        modify("Message to Recipient")
        {
            Editable = IsEditable;
        }
        modify("Debit Amount")
        {
            Editable = IsEditable;
            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
            end;

        }
        modify("Credit Amount")
        {
            Editable = IsEditable;
            trigger OnAfterValidate()
            begin
                UpdateVendorBeneficiaryName();
            end;

        }
        modify("Cheque No.")
        {
            Editable = ChequeFieldsEditable;
            trigger OnAfterValidate()
            begin
                rec."E3 UTR No." := Rec."Cheque No.";
            end;
        }
        modify("Cheque Date")
        {
            Editable = ChequeFieldsEditable;
        }
    }

    actions
    {
        addafter("Post and &Print")
        {
            action(CardPayment)
            {
                Caption = 'Check Print';
                ApplicationArea = All;
                Image = Payment;
                Visible = ShowCardPayment;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    GenJnlLine: Record "Gen. Journal Line";
                    ChequeJnlLine: Record "Gen. Journal Line";
                begin
                    if Rec.Status <> Rec.Status::Approved then
                        Error('You can print the Card Payment Report only when Status is Approved.');

                    if CardPaymentReportID = 0 then
                        Error('Card Payment Report is not configured for Bank Account %1.',
                            Rec."Bal. Account No.");

                    // Validate all journal lines having the same cheque number.
                    ChequeJnlLine.Reset();
                    ChequeJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                    ChequeJnlLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
                    ChequeJnlLine.SetRange("Cheque No.", Rec."Cheque No.");
                    if ChequeJnlLine.FindSet() then
                        repeat
                            if ChequeJnlLine.Status <> ChequeJnlLine.Status::Approved then
                                Error(
                                    'Cheque No. %1 cannot be printed. Journal line Document No. %2 has Status %3. All lines with the same cheque number must be Approved.',
                                    Rec."Cheque No.",
                                    ChequeJnlLine."Document No.",
                                    ChequeJnlLine.Status);
                        until ChequeJnlLine.Next() = 0;

                    GenJnlLine.Reset();
                    GenJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
                    GenJnlLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
                    GenJnlLine.SetRange("Document No.", Rec."Document No.");

                    Report.RunModal(CardPaymentReportID, true, true, GenJnlLine);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        RecCopy: Record 81; // Replace with your actual table name
    begin
        blnEdit := false;
        isEdit := true;
        RecCopy.Copy(Rec);
        IsEditable := true;
        isedit := true;
        // Loop through the records to check your condition
        if RecCopy.FindSet() then
            repeat
                // Check if your field is not blank (e.g., YourField <> '')
                if RecCopy."VLE Doc No." <> '' then begin
                    // Set IsEditable to false if the condition is met
                    restrict := true;
                    exit;
                end;
                if RecCopy."Document No" <> '' then begin
                    restrict := true;
                    exit;
                end;

            until RecCopy.Next() = 0;
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateVendorBalance();
        UpdateCardPaymentAction();
        AmountEdit();
        SetPageEditable();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        UpdateVendorBalance();
        UpdateCardPaymentAction();
        AmountEdit();
        SetPageEditable();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        // Allow the user to enter a new payment journal line.
        IsEditable := true;
        BeneficiaryNameEnabled := Rec."Document No" = '';
        isEdit := true;
        if restrict then begin
            message('You cannot create a new payment journal line because there is already a line with a Bank pay later/Advance PO process.');
            Error('You cannot create a new payment journal line because there is already a line with a Bank pay later/Advance PO process.');
        end;

    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        if rec."Document No" <> '' then
            restrict := true;
    end;

    local procedure AmountEdit()
    var
        vendLedgerEntry: Record "Vendor Ledger Entry";
    begin
        isEdit :=
        (Rec.Status <> Rec.Status::"Pending Approval") and
        (Rec.Status <> Rec.Status::Approved);

        if (rec."VLE Doc No." <> '') then begin
            vendLedgerEntry.Reset();
            vendLedgerEntry.SetRange("Document No.", rec."VLE Doc No.");
            if vendLedgerEntry.Find('-') then
                isEdit := false;
        end
        else
            isEdit := true;

    end;

    local procedure UpdateCardPaymentAction()
    var
        BankAccount: Record "Bank Account";
    begin
        ShowCardPayment := false;
        CardPaymentReportID := 0;

        if Rec."Bal. Account Type" <> Rec."Bal. Account Type"::"Bank Account" then
            exit;

        if Rec."Bal. Account No." = '' then
            exit;

        if not BankAccount.Get(Rec."Bal. Account No.") then
            exit;

        CardPaymentReportID := BankAccount."Payment Report ID";
        ShowCardPayment := CardPaymentReportID <> 0;
    end;

    local procedure SetPageEditable()
    begin
        IsEditable :=
            (Rec.Status <> Rec.Status::"Pending Approval") and
            (Rec.Status <> Rec.Status::Approved);

        ChequeFieldsEditable :=
        (Rec.Status <> Rec.Status::"Pending Approval") and
        (Rec.Status <> Rec.Status::Approved);

        if rec."VLE Doc No." <> '' then
            IsEditable := false;
        BeneficiaryNameEnabled := Rec."Document No" = '';
    end;


    local procedure UpdateVendorBeneficiaryName()
    var
        Vendor: Record Vendor;
        PayingBankAccount: Record "Bank Account";
        PayingBankIFSC: Text;
    begin
        if Rec."Account Type" <> Rec."Account Type"::Vendor then
            exit;

        if not Vendor.Get(Rec."Account No.") then begin
            Clear(Rec."Beneficiary Name");
            exit;
        end;

        if Rec."Bal. Account Type" = Rec."Bal. Account Type"::"Bank Account" then
            if PayingBankAccount.Get(Rec."Bal. Account No.") then
                PayingBankIFSC := PayingBankAccount."IFSC Code";

        Rec.UpdatePaymentBeneficiaryName(Vendor, PayingBankIFSC);
    end;

    local procedure UpdateVendorBalance()
    var
        Vendor: Record Vendor;
    begin
        Clear(VendorDebitBalanceLCY);
        Clear(VendorCreditBalanceLCY);

        if (Rec."Account Type" <> Rec."Account Type"::Vendor) or
           (Rec."Account No." = '')
        then
            exit;

        if not Vendor.Get(Rec."Account No.") then
            exit;

        Vendor.CalcFields("Balance (LCY)");

        if Vendor."Balance (LCY)" > 0 then
            VendorDebitBalanceLCY := Vendor."Balance (LCY)"
        else
            VendorCreditBalanceLCY := -Vendor."Balance (LCY)";
    end;

    var
        Vendor: Record Vendor;
        ShowCardPayment: Boolean;
        CardPaymentReportID: Integer;
        blnEdit: Boolean;
        isEdit: Boolean;
        IsEditable: Boolean;
        restrict: boolean;
        ChequeFieldsEditable: Boolean;
        VendorDebitBalanceLCY: Decimal;
        VendorCreditBalanceLCY: Decimal;
        BeneficiaryNameEnabled: Boolean;
}