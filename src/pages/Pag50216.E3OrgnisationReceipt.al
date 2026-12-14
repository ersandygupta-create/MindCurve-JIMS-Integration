page 50216 "E3 Organization Receipt"
{
    Caption = 'Organization Receipt';
    PageType = Card;
    SourceTable = "E3 Organization Receipt";
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {

                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the entry number.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document number.';
                    trigger OnAssistEdit()
                    begin
                        if Rec.AssistEdit(xRec) then
                            CurrPage.Update();
                    end;
                }
                field("HIS Document Type"; Rec."HIS Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the HIS document type.';
                }
                field("Document Date"; Rec."Document Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document date.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Shortcut Dimension 1 Code.';
                }
                field("Received Amount"; Rec."Received Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the received amount.';
                }
                field("Account Type"; Rec."Account Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the account type.';
                }
                field("Account No."; Rec."Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the account.';
                }
                field("Bal. Account Type"; Rec."Bal. Account Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the balance account type.';
                }
                field("Bal. Account No"; Rec."Bal. Account No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the balance account.';
                }
                field("Instrument No."; Rec."Instrument No.")
                {
                    ApplicationArea = All;
                    Caption = 'UTR No.';
                    ToolTip = 'Specifies the instrument number.';
                }
                field("Instrument Date"; Rec."Instrument Date")
                {
                    ApplicationArea = All;
                    Caption = 'UTR Date';
                    ToolTip = 'Specifies the instrument date.';
                }
                field(Remarks; Rec.Remarks)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a value Remark/Comment';
                }
            }
            part(AllocationReceipt; "E3 Allocation Receipt List")
            {
                ApplicationArea = All;
                Visible = false;

                SubPageLink =
                        "Receipt No." = FIELD("Document No.");
            }

            part(BillApplication; "E3 Bill Application List")
            {
                ApplicationArea = All;
                Visible = false;

                SubPageLink =
                        "Receipt No." = FIELD("Document No."),
                        "Allocation Receipt Entry No." = field("Selected Allocation Entry No.");
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Create Orgnization Entries")
            {
                ApplicationArea = All;
                Image = CreateLedgerBudget;
                Promoted = true;
                Visible = false;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Executes the Create Orgnization Entries action.';
                Caption = 'Create Orgnization Entries';
                trigger OnAction();
                var
                    OrgnizationReceiptMgmt: Codeunit "E3 Settlement Process Mgmt.";
                begin
                    OrgnizationReceiptMgmt.InitGenJnlLineSettlementProcess(rec);

                end;
            }
            action("Post Revenue Entries")
            {
                ApplicationArea = All;
                Image = PostBatch;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Executes the Post OrgnizationReceiptMgmt Entries action.';
                Caption = 'Post OrgnizationReceiptMgmt Entries';
                trigger OnAction();
                var
                    OrgnizationReceiptMgmt: Codeunit "E3 Settlement Process Mgmt.";
                begin

                    OrgnizationReceiptMgmt.CreateAndPostSettlement(Rec);
                end;
            }
        }
    }
    // Inside your Parent Card Page code:
    procedure UpdateAllocationSubpage()
    begin
        // Replace 'AllocationReceiptSubpage' with the actual control name of your subpage on the parent card
        CurrPage.AllocationReceipt.Page.RefreshData();
    end;
}