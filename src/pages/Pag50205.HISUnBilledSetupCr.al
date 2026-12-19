page 50205 "E3 HIS UnBilled Setup"
{
    ApplicationArea = All;
    Caption = 'UnBilled Setup Cr';
    PageType = List;
    SourceTableView = SORTING("Entry No.") WHERE("Type" = FILTER(UnBilledRevenueCr));
    SourceTable = "E3 HIS GL Accounts Mapping";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the value of the Entry No. field';
                    ApplicationArea = All;
                }
                field(Type; Rec.Type)
                {
                    ToolTip = 'Specifies the value of the Type field';
                    ApplicationArea = All;
                }
                field("HIS Document Type"; Rec."MOP Code")
                {
                    ApplicationArea = All;
                    Caption = 'Unbilled Type';
                    ToolTip = 'Specifies the value of the UnBilled Type field.';
                }
                field("Account Type"; Rec."Account Type")
                {
                    ToolTip = 'Specifies the value of the Account Type field';
                    ApplicationArea = All;
                }
                field("GL Account No."; Rec."Account No.")
                {
                    ToolTip = 'Specifies the value of the GL Account No. field';
                    ApplicationArea = All;
                }
                field("GL Account Name"; Rec."Account Name")
                {
                    ToolTip = 'Specifies the value of the GL Account Name field';
                    ApplicationArea = All;
                }
                field("MOU Discount G/L Account"; Rec."MOU Discount G/L Account")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the MOU Discount G/L Account field.';
                }
                field("MOU Discount G/L Account Name"; Rec."MOU Discount G/L Account Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the MOU Discount G/L Account Name field.';
                }
                field("Discount G/L Account"; Rec."Discount G/L Account")
                {
                    ApplicationArea = All;
                    Caption = 'Add On Discount';
                    ToolTip = 'Specifies the value of the Discount G/L Account field.';
                }
                field("Discount G/L Account Name"; Rec."Discount G/L Account Name")
                {
                    ApplicationArea = All;
                    Caption = 'Add On Discount Name';
                    ToolTip = 'Specifies the value of the Discount G/L Account Name field.';
                }

            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec.Type := Rec.Type::UnBilledRevenueCr
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Type := Rec.Type::UnBilledRevenueCr
    end;

}
