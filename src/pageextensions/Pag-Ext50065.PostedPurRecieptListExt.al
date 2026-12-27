pageextension 50065 "Posted Pur Receipt List Ext" extends "Posted Purchase Receipts"
{

    layout
    {
        addafter("Location Code")
        {
            field("Vendor Invoice No."; Rec."Vendor Invoice No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies a value posted Vendor Invoice No. field.';
            }
            field("Posting Description"; Rec."Posting Description")
            {
                ApplicationArea = All;
                Editable = false;
                Caption = 'Posting Description';
                ToolTip = 'Specifies a posting description of the order.';
            }
            field("Purchase Invoice No"; Rec."Purchase Invoice No")
            {
                ApplicationArea = all;
                ToolTip = 'Purchase Invoice No.';
            }
            field("Purchase Invoice Created"; Rec."Purchase Invoice Created")
            {
                ApplicationArea = all;
                ToolTip = 'Purchase Invoice Created';
            }
            field("Capitalization Lines Created"; Rec."Capitalization Lines Created")
            {
                ApplicationArea = All;
                ToolTip = 'Shows whether capitalization lines have been created for this posted receipt.';
            }

        }

    }

    actions
    {
        addlast(processing)
        {
            action(CreateInvoicesForSelected)
            {
                ApplicationArea = All;
                Caption = 'Create Invoices for Selected';
                Image = Create;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Generates Purchase Invoices for the selected Posted Purchase Receipt records.';

                trigger OnAction()
                var
                    PurchRcptHeader: Record "Purch. Rcpt. Header";
                    PurchRcptHeader2: Record "Purch. Rcpt. Header";
                    GRNInvoiceMgmt: Codeunit "E3 GRN Invoice Management";
                    FirstBUCode: Code[20];
                begin
                    CurrPage.SetSelectionFilter(PurchRcptHeader);

                    if not PurchRcptHeader.FindSet() then
                        Error('Please select at least one Posted Purchase Receipt.');

                    // Get first selected receipt Business Unit
                    FirstBUCode := PurchRcptHeader."Shortcut Dimension 1 Code";

                    // Validate all selected receipts
                    repeat
                        if PurchRcptHeader."Shortcut Dimension 1 Code" <> FirstBUCode then
                            Error(
                                'You cannot create Purchase Invoices for different Business Units. Please select receipts belonging to the same Business Unit.');
                    until PurchRcptHeader.Next() = 0;

                    // Create invoices after successful validation
                    Clear(PurchRcptHeader);
                    CurrPage.SetSelectionFilter(PurchRcptHeader);
                    GRNInvoiceMgmt.CreateInvoicesFromSelectedReceipts(PurchRcptHeader);
                end;
            }
            action(CleanupData)
            {
                ApplicationArea = All;
                Caption = 'Cleanup Data';
                Image = Create;
                Visible = false;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Cleanup Data';

                trigger OnAction()
                var
                    GRNInvoiceMgmt: Codeunit "E3 Invoice Cleanup Management";
                begin
                    GRNInvoiceMgmt.DeleteAllPurchaseInvoicesForcefully();
                end;
            }
            action(ResetLineStatus)
            {
                ApplicationArea = all;
                Caption = 'Reset Line Status.';
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Reset Line';
                Image = ResetStatus;
                Visible = ShowResetLineStatus;
                trigger OnAction()
                var
                    PurchRecpLine: Record "Purch. Rcpt. Line";
                    InvoiceCleanup: Codeunit "E3 Invoice Cleanup Management";

                begin
                    InvoiceCleanup.ResetPurchaseInvCreated(Rec."No.");
                end;
            }
            action(StartCapitalizationProcess)
            {
                ApplicationArea = All;
                Caption = 'Start Capitalization Process';
                Image = FixedAssets;
                Promoted = true;
                Visible = false;
                PromotedCategory = Process;
                PromotedOnly = true;
                AccessByPermission = tabledata "E3 Capitalization Line" = I;
                ToolTip = 'Create capitalization lines for the current posted purchase receipt and open the lines.';

                trigger OnAction()
                var
                    CapitalizationLine: Record "E3 Capitalization Line";
                    StartCapitalization: Codeunit "E3 Start Capitalization";
                    PurchRecHeader: Record "Purch. Rcpt. Header";
                begin
                    if PurchRecHeader.Get(Rec."No.") then
                        if not PurchRecHeader."Capex Order" then
                            Error('Capex Order must be enabled before starting capitalization.');
                    StartCapitalization.CreateLines(Rec, CapitalizationLine);
                    Page.Run(Page::"E3 Capitalization Lines", CapitalizationLine);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId) then begin
            ShowResetLineStatus := UserSetup."Allow Reset Line Status";
            if UserSetup."Purchase Resp. Ctr. Filter" <> '' then
                Rec.SetFilter(
                    "Responsibility Center",
                    UserSetup."Purchase Resp. Ctr. Filter");
        end;
    end;


    var
        ShowResetLineStatus: Boolean;

}