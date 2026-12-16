tableextension 50006 "E3 HIS Purch. Rcpt. Header" extends "Purch. Rcpt. Header"
{
    fields
    {
        field(50000; "E3 Capex Type"; Enum "E3 Capex Type")
        {
            Caption = 'Capex Type';
            DataClassification = CustomerContent;
        }
        field(50001; "E3 Work Order Type"; Enum "E3 Work Order Type")
        {
            Caption = 'Work Order Type';
            DataClassification = CustomerContent;
        }
        field(50002; "E3 Item Type"; Enum "E3 HIS Item Type")
        {
            Caption = 'Item Type';
            DataClassification = CustomerContent;
        }
        field(50004; "E3 Delivery Terms"; Text[150])
        {
            Caption = 'Delivery Terms';
            DataClassification = CustomerContent;
        }
        field(50005; "Store Name"; Text[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Store Name';
        }
        field(50008; "W/S DL No."; Text[60])
        {
            Caption = 'W/S DL No.';
            DataClassification = CustomerContent;
        }

        field(50009; "Retail DL No."; Text[60])
        {
            Caption = 'Retail DL No.';
            DataClassification = CustomerContent;
        }
        field(50010; "E3 Indent No."; Code[20])
        {
            Caption = 'Indent No.';
            DataClassification = CustomerContent;
        }
        field(50011; "Exp. CN Value"; Decimal)
        {
            Caption = 'Exp. CN Value';
            DataClassification = CustomerContent;
        }
        field(50016; "Voucher Type"; Code[20])
        {
            Caption = 'Voucher Type';
            DataClassification = CustomerContent;
        }
        field(50017; "GRN Voucher Type Name"; Text[60])
        {
            Caption = 'GRN Voucher Type Name';
            DataClassification = CustomerContent;
        }
        field(50018; "Print Caption"; Text[50])
        {
            Caption = 'Print Caption';
            DataClassification = CustomerContent;
        }
        field(50020; Sync; Boolean)
        {
            Caption = 'Sync';
            DataClassification = CustomerContent;
        }
        field(70001; "Purchase Invoice No"; code[20])
        {
            Caption = 'Purchase Invoice No.';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(70002; "Purchase Invoice Created"; Boolean)
        {
            Caption = 'Purchase Invoice Created';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(70003; "Vendor Invoice No."; Text[35])
        {
            Caption = 'Vendor Invoice No';
            DataClassification = ToBeClassified;
        }
        field(70004; "Capitalization Lines Created"; Boolean)
        {
            Caption = 'Capitalization Lines Created';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(81110; "Capex Order"; boolean)
        {
            Caption = 'Capex Order';
            DataClassification = CustomerContent;
        }
        field(50007; "Purchase Narration"; Text[160])
        {
            Caption = 'Purchase Narration';
            DataClassification = CustomerContent;
        }
        field(50023; "Item Type"; Code[20])
        {
            Caption = 'Item Type';
            DataClassification = CustomerContent;
            TableRelation = "E3 Item Type".Code;
        }
        field(50024; "Make Name"; Text[60])
        {
            Caption = 'Make Name';
            DataClassification = CustomerContent;
        }
        field(50025; "Net Amount"; Decimal)
        {
            Caption = 'Net Amount';
            DataClassification = CustomerContent;
        }

    }
}
