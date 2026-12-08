page 50218 "E3 Bill Application List"
{
    Caption = 'Bill Application List';
    PageType = ListPart;
    SourceTable = "E3 Bill Application";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the entry number.';
                }
                field("Receipt No."; Rec."Receipt No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the Receipt No.';

                }
                field("Customer Code"; Rec."Customer Code")
                {
                    ApplicationArea = All;

                    Editable = false;
                    ToolTip = 'Specifies the customer code.';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the Customer Name.';
                }
                field("Bill No"; Rec."Bill No")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the bill number.';
                }
                field("Bill Date"; Rec."Bill Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Caption = 'Posting Date';
                    ToolTip = 'Specifies the bill date.';
                }
                field("Patient Name"; Rec."Patient Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the patient name.';
                }
                field(UHIDNo; Rec.UHIDNo)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the UHID number.';
                }
                field("E3 Encounter No.";
                rec."E3 Encounter No.")
                {
                    Caption = 'Encounter No.';
                    ToolTip = 'Encounter No.';
                    ApplicationArea = all;
                    Editable = false;
                }

                field("Revenue Bill Amount"; Rec."Revenue Bill Amount")
                {
                    ApplicationArea = all;
                    ToolTip = 'Bill Amount';
                    Editable = false;
                }
                field("Bill Amount"; Rec."Bill Amount")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the bill amount.';
                }
                field("Payment Received"; Rec."Payment Received")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payment received.';
                    Editable = IsEditable;
                    trigger OnValidate()
                    begin
                        CurrPage.Update(false);
                    end;

                }
                field("TDS Amount"; Rec."TDS Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the TDS amount.';
                    Editable = IsEditable;
                }
                field("Disallowed Reg. Wise"; Rec."Disallowed Reg. Wise")
                {
                    ApplicationArea = All;
                    Editable = IsEditable;
                    ToolTip = 'Specifies the registration-wise disallowed amount.';
                }
                field("Disallowed Billable"; Rec."Disallowed Billable")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the billable disallowed amount.';
                    Editable = IsEditable;
                }
                field("Med PRF"; Rec."Med PRF")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the Med PRF.';
                }
                field("Disallowed Security"; Rec."Disallowed Security")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the security disallowed amount.';
                    Editable = IsEditable;
                }

                field("Total Received From TPA"; Rec."Total Received From TPA")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the total amount received from TPA.';
                    Editable = IsEditable;
                }
                field("Excess Billable"; Rec."Excess Billable")
                {
                    ApplicationArea = All;
                    Editable = IsEditable;
                    ToolTip = 'Specifies the excess billable amount.';
                }
                field("Balance Amount"; Rec."Balance Amount")
                {
                    ApplicationArea = all;
                    Editable = false;
                    ToolTip = 'Balance Amount';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(BillApplicationData)
            {
                ApplicationArea = All;
                Caption = 'Get Data';
                Image = GetLines;
                ToolTip = 'Retrieve receipt data for the selected customer and insert it into Bill Application.';

                trigger OnAction()
                var
                    BillAppImportReport: Report "E3 Bill Application Import";
                    OrgReceipt: Record "E3 Organization Receipt";
                    DocNo: Code[50];
                begin
                    DocNo := Rec.GetFilter("Receipt No.");
                    if DocNo = '' then
                        DocNo := Rec."Receipt No.";

                    // Correctly fetch the header record using SetRange instead of .Get()
                    OrgReceipt.Reset();
                    OrgReceipt.SetRange("Document No.", DocNo);
                    if not OrgReceipt.FindFirst() then
                        exit;

                    if OrgReceipt."Selected Allocation Entry No." = 0 then
                        error('Please select a line in Subpage Allocation Receipt.');

                    // Pass the customer code into the report
                    BillAppImportReport.SetCustomerFilter(OrgReceipt."Selected Customer CodeCode");
                    BillAppImportReport.SetEntryNo(OrgReceipt."Selected Allocation Entry No.");
                    BillAppImportReport.SetReceiptNo(OrgReceipt."Document No.");
                    BillAppImportReport.RunModal();
                end;
            }
            action(CreateJV)
            {
                ApplicationArea = All;
                Caption = 'Post JV';
                Image = PostBatch;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Create Journal Voucher entries for the selected bill application records.';

                trigger OnAction()
                var
                    BillApp: Record "E3 Bill Application";
                    BillAppJV: Record "E3 Bill Application";
                    GenJnlLine: Record "Gen. Journal Line";
                    HisIntegrationSetupLine: Record "E3 HIS Integration Setup Line";
                    MappingSetup: Record "E3 Settlement Mapping Setup";
                    OrgReceipt: Record "E3 Organization Receipt";
                    GenJnlBatch: Record "Gen. Journal Batch";
                    LineNo: Integer;
                    TemplateName: Code[20];
                    BatchName: Code[20];
                    TotalDebit: Decimal;

                begin
                    // 1. Get selected records
                    CurrPage.SetSelectionFilter(BillApp);

                    hisintegrationSetupLine.Reset();
                    hisintegrationSetupLine.SetRange(Type, hisintegrationSetupLine.Type::Settlement);
                    if not hisintegrationSetupLine.FindFirst() then
                        error('HIS Integration Setup is not configured for Settlement. Please configure it first.');


                    if not BillApp.FindSet() then
                        error('Please select at least one record.');


                    BillAppJV.SetRange("Receipt No.", BillApp."Receipt No.");
                    BillAppJV.SetRange("Customer Code", BillApp."Customer Code");
                    BillAppJV.SetRange("JV Created", false);
                    BillAppJV.SetFilter("Total Received From TPA", '<>%1', 0);

                    if not BillAppJV.FindSet() then
                        error('Please select at least one record.');

                    // 2. Fetch Setup Mappings
                    MappingSetup.Get();

                    // Define your General Journal Template and Batch name here (adjust as needed)
                    TemplateName := hisintegrationSetupLine."General Journal Template Code";
                    BatchName := hisintegrationSetupLine."General Journal Batch Code";

                    GenJnlBatch.Get(TemplateName, BatchName);

                    // Find last line no to append properly
                    GenJnlLine.Reset();
                    GenJnlLine.SetRange("Journal Template Name", TemplateName);
                    GenJnlLine.SetRange("Journal Batch Name", BatchName);
                    if GenJnlLine.FindLast() then
                        LineNo := GenJnlLine."Line No." + 10000
                    else
                        LineNo := 10000;

                    // 3. Loop through each selected bill application record
                    repeat
                        // if BillApp."JV Created" then
                        //     continue;
                        // Optional: Get parent organization receipt for the Balance Account / Document details
                        OrgReceipt.Reset();
                        OrgReceipt.SetRange("Document No.", BillApp."Receipt No.");
                        if not OrgReceipt.FindFirst() then
                            Clear(OrgReceipt);

                        // --- LINE 1: Balance A/c No (Dr) ---
                        if BillAppJV."Payment Received" <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::"G/L Account", OrgReceipt."Account No.",
                                BillAppJV."Payment Received", 0, BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.",
                                BillAppJV."E3 Encounter No.");


                        // --- LINE 2: Disallowed Reg. Wise (Dr) ---
                        if BillAppJV."Disallowed Reg. Wise" <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::"G/L Account", MappingSetup."Disallowed Reg. Wise Account",
                                BillAppJV."Disallowed Reg. Wise", 0, BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.", BillAppJV."E3 Encounter No.");


                        // --- LINE 3: Disallowed Billable (Dr) ---
                        if BillAppJV."Disallowed Billable" <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::"G/L Account", MappingSetup."Disallowed Billable Account",
                                BillAppJV."Disallowed Billable", 0, BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.", BillAppJV."E3 Encounter No.");


                        // --- LINE 4: Disallowed Security (Dr) ---
                        if BillAppJV."Disallowed Security" <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::"G/L Account", MappingSetup."Disallowed Security Account",
                                BillAppJV."Disallowed Security", 0, BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.", BillAppJV."E3 Encounter No.");


                        // --- LINE 5: TDS Amount (Dr) ---
                        if BillAppJV."TDS Amount" <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::"G/L Account", MappingSetup."TDS Account No.",
                                BillAppJV."TDS Amount", 0, BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.", BillAppJV."E3 Encounter No.");

                        if BillAppJV."Excess Billable" <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::"G/L Account", MappingSetup."Excess Billable Account",
                                0, BillAppJV."Excess Billable", BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.", BillAppJV."E3 Encounter No.");


                        // --- LINE 6: Customer CU00008 (Cr) ---
                        // Total Credit amount equals the sum of all debits



                        TotalDebit := BillAppJV."Payment Received" + BillAppJV."Disallowed Reg. Wise" +
                                      BillAppJV."Disallowed Billable" + BillAppJV."Disallowed Security" + BillAppJV."TDS Amount" - BillAppJV."Excess Billable";

                        if TotalDebit <> 0 then
                            CreateGenJnlLine(TemplateName, BatchName, LineNo, GenJnlLine."Document Type"::Payment,
                                BillAppJV."Document No.", GenJnlLine."Account Type"::Customer, BillAppJV."Customer Code",
                                0, TotalDebit, BillAppJV."Customer Code", BillAppJV."Bill No", OrgReceipt."Shortcut Dimension 1 Code"
                                , BillAppJV."Patient Name", BillAppJV.UHIDNo, OrgReceipt."Instrument No.", OrgReceipt."Document No.", BillAppJV."E3 Encounter No.");

                        BillAppJV."JV Created" := true;
                        BillAppJV.Modify(false);
                    until BillAppJV.Next() = 0;

                    BillAppJV.Reset();
                    BillAppJV.SetRange("Receipt No.", BillApp."Receipt No.");
                    BillAppJV.SetRange("Customer Code", BillApp."Customer Code");
                    BillAppJV.SetFilter("Total Received From TPA", '%1', 0);
                    if BillAppJV.FindSet() then
                        BillAppJV.DeleteAll(false);
                    GenJnlLine.Reset();
                    GenJnlLine.SetRange("Journal Template Name", TemplateName);
                    GenJnlLine.SetRange("Journal Batch Name", BatchName);
                    if GenJnlLine.FindFirst() then begin
                        Codeunit.Run(Codeunit::"Gen. Jnl.-Post", GenJnlLine);
                        Message('Journal Voucher lines have been successfully created and posted.');
                    end else
                        Message('Journal Voucher lines have been successfully created.');


                end;
            }

        }

    }

    trigger OnAfterGetRecord()
    begin
        UpdateMedPRF();
    end;




    local procedure UpdateMedPRF()
    var
        RevenueLine: Record "E3 HIS Revenue Line";
        MedPRFCode: Record "E3 Med PRF";
        TotalMedPRF: Decimal;
    begin
        TotalMedPRF := 0;

        RevenueLine.Reset();
        RevenueLine.SetRange("Document No.", Rec."Bill No");

        if RevenueLine.FindSet() then
            repeat
                if MedPRFCode.Get(RevenueLine."Service Item Code") then
                    TotalMedPRF += RevenueLine.Amount;
            until RevenueLine.Next() = 0;

        Rec."Med PRF" := TotalMedPRF;
    end;

    procedure SetCustomerFilter(DocNo: Code[20]; AllocationEntryNo: Integer)
    begin
        Rec.Reset();
        Rec.SetRange("Document No.", DocNo);
        Rec.SetRange("Allocation Receipt Entry No.", AllocationEntryNo);
        CurrPage.Update(false);
    end;

    procedure SetAllocationFilter(DocNo: Code[20]; AllocationEntryNo: Integer)
    begin
        Rec.Reset();
        Rec.SetRange("Receipt No.", DocNo);
        Rec.SetRange("Allocation Receipt Entry No.", AllocationEntryNo);
        CurrPage.Update(false);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        UpdateAllocationFilter();
        if Rec."JV Created" = true then
            IsEditable := false
        else
            IsEditable := true;
    end;

    procedure UpdateAllocationFilter()
    var
        RecordA: Record "E3 Organization Receipt";
        DocNo: Code[20];
    begin
        DocNo := Rec.GetFilter("Document No.");
        if DocNo = '' then
            DocNo := Rec."Receipt No.";
        if DocNo = '' then
            DocNo := Rec."Document No.";

        if DocNo <> '' then begin
            RecordA.Reset();
            RecordA.SetRange("Document No.", DocNo);
            if RecordA.FindFirst() then begin
                // Filter Table C correctly using SetRange instead of .Get()
                Rec.SetRange("Receipt No.", DocNo);
                Rec.SetRange("Allocation Receipt Entry No.", RecordA."Selected Allocation Entry No.");
            end;
        end;
    end;
    // Helper procedure to insert Gen. Journal Lines cleanly
    local procedure CreateGenJnlLine(TemplateName: Code[20]; BatchName: Code[20]; var LineNo: Integer;
        DocType: Enum "Gen. Journal Document Type"; DocNo: Code[50];
                     AccType: Enum "Gen. Journal Account Type";
                     AccNo: Code[20];
                     Amt: Decimal;
                     AmtLCY: Decimal;
                     CustNo: Code[20];
                     DescriptionText: Text[100];
                     BU: Code[20];
                     PatientName: text[100];
                     UHID: Code[50];
                     UTNo: Code[50];
                     ReceiptNo: Code[50];
                     EncounterNo: Code[50])
    var
        GenJnlLine: Record "Gen. Journal Line";
    begin
        GenJnlLine.Init();
        GenJnlLine."Journal Template Name" := TemplateName;
        GenJnlLine."Journal Batch Name" := BatchName;
        GenJnlLine."Line No." := LineNo;
        GenJnlLine."Document Type" := GenJnlLine."Document Type"::" ";
        GenJnlLine."Document No." := ReceiptNo;
        GenJnlLine."Posting Date" := WorkDate();


        GenJnlLine."Account Type" := AccType;
        GenJnlLine."Account No." := AccNo;
        GenJnlLine."E3 Patient Name" := PatientName;
        GenJnlLine."E3 UTR No." := UTNo;
        GenJnlLine."E3 UHID" := UHID;
        GenJnlLine."External Document No." := DescriptionText;
        GenJnlLine."E3 HIS Document Type" := 'Settlement';
        GenJnlLine.Validate("Location Code", BU);
        GenJnlLine.Validate("Shortcut Dimension 1 Code", BU);
        GenJnlLine.Description := CopyStr(DescriptionText, 1, MaxStrLen(GenJnlLine.Description));

        if Amt > 0 then
            GenJnlLine.Amount := Amt
        else
            GenJnlLine.Amount := -1 * AmtLCY;

        // If account type is Customer, map balancing/customer details appropriately
        // if AccType = AccType::Customer then
        //     GenJnlLine."Bal. Account No." := CustNo;
        GenJnlLine.Validate(Amount);

        GenJnlLine.Insert(true);
        LineNo += 10000;

    end;

    var
        IsEditable: Boolean;



}