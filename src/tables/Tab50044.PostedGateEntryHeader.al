table 50044 "E3 Posted Gate Entry Header"
{
    DataClassification = ToBeClassified;
    DataCaptionFields = PostedNo, "Document No.", "Outward Document No.", "Entry Type";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';

            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(2; "Gate Pass Type"; Enum "E3 Gate Pass Type")
        {
            Caption = 'Gate Pass Type';
            DataClassification = CustomerContent;
        }
        field(3; "Entry Type"; Enum "E3 Gate Pass Entry Type")
        {
            Caption = 'Entry Type';
            DataClassification = CustomerContent;
        }
        field(4; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(5; "Purpose Code"; Code[20])
        {
            Caption = 'Purpose Code';
            DataClassification = CustomerContent;
            TableRelation = "E3 Purpose Type".Code;
            trigger OnValidate()
            var
                PurposeType: Record "E3 Purpose Type";
            begin
                if PurposeType.Get("Purpose Code") then
                    "Purpose Description" := PurposeType.Description
                else
                    Clear("Purpose Description");
            end;
        }
        field(6; "Person/Mode"; Code[20])
        {
            Caption = 'Person/Mode';
            DataClassification = CustomerContent;
        }
        field(7; "Mode"; Code[30])
        {
            Caption = 'Mode';
            DataClassification = CustomerContent;
        }
        field(8; "LR No."; Code[30])
        {
            Caption = 'LR No.';
            DataClassification = CustomerContent;
        }
        field(9; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            DataClassification = CustomerContent;
        }
        field(11; "To Destination Code"; Code[20])
        {
            Caption = 'To Destination Code';
            DataClassification = CustomerContent;
            TableRelation = "E3 To Destination Type".Code;
            trigger OnValidate()
            var
                ToDestinationRec: Record "E3 To Destination Type";
            begin
                if ToDestinationRec.Get("To Destination Code") then
                    "To Destination Name" := ToDestinationRec.Description
                else
                    "To Destination Name" := '';
            end;
        }
        field(12; "Vendor No."; Code[20])
        {
            Caption = 'Vendor No.';
            DataClassification = CustomerContent;
            TableRelation = "Vendor";
            ValidateTableRelation = false;

            trigger OnValidate()
            begin
                "Vendor Name" := '';
                if Vendor.Get("Vendor No.") then
                    "Vendor Name" := Vendor.Name;
            end;
        }
        field(13; "Vendor Name"; Text[100])
        {
            Caption = 'Vendor Name';
            DataClassification = CustomerContent;
        }
        field(14; Person; Text[100])
        {
            Caption = 'Person';
            DataClassification = CustomerContent;
        }
        field(15; Status; Enum "E3 Gate Pass Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }
        field(16; "Expected Return Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Expected Return Date';
        }
        field(17; "Reference Document No."; Code[20])
        {
            Caption = 'Reference Document No.';
            DataClassification = CustomerContent;
        }
        field(18; Remarks; Text[150])
        {
            Caption = 'Remarks';
            DataClassification = CustomerContent;
        }
        field(19; PostedNo; Code[20])
        {
            Caption = 'Posted Inward Receipt No.';
            DataClassification = CustomerContent;
        }
        field(20; "Posted Entry No."; Integer)
        {
            Caption = 'Posted Entry No.';
            AutoIncrement = true;
            DataClassification = CustomerContent;
        }
        field(22; "To Destination Name"; Text[100])
        {
            Caption = 'To Destination Name';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(23; "Purpose Description"; Text[100])
        {
            Caption = 'Purpose Description';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(24; "From Department Code"; Code[20])
        {
            Caption = 'From Department Code';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(2));
            ValidateTableRelation = false;
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                DimensionValue: Record "Dimension Value";
            begin
                if DimensionValue.Get("From Department Code") then
                    "From Department Name" := DimensionValue.Name
                else
                    "From Department Name" := '';
            end;
        }
        field(25; "From Department Name"; Text[100])
        {
            Caption = 'From Department Name';
            DataClassification = CustomerContent;
        }
        field(26; "Shortcut Dimension 1 Code"; Code[20])
        {
            CaptionClass = '1,1,1';
            Caption = 'Shortcut Dimension 1 Code';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(1));
            ValidateTableRelation = false;
            DataClassification = CustomerContent;
        }
        field(27; "Posted Gate Entry Outward No."; Code[20])
        {
            Caption = 'Posted Gate Entry Outward No.';
            DataClassification = CustomerContent;
        }
        field(28; "Cancel GE Remark"; Text[200])
        {
            Caption = 'Cancel GE Remark';
            DataClassification = CustomerContent;
        }
        field(201; "Inward Document No."; COde[20])
        {
            Caption = 'Posted Inward Document No.';
            DataClassification = CustomerContent;
        }
        field(202; "Outward Document No."; Code[20])
        {
            Caption = 'Posted Outward Document No.';
        }
    }

    keys
    {
        key(PK; "Posted Entry No.")
        {
            Clustered = true;
        }
    }

    var
        Vendor: Record Vendor;

}