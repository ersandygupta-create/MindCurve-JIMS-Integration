table 50109 "E3 Capitalization Line"
{
    Caption = 'Capitalization Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(3; "GRN Line No."; Integer)
        {
            Caption = 'GRN Line No.';
        }
        field(4; "Receipt No."; Code[20])
        {
            Caption = 'Receipt No.';
        }
        field(5; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(6; "Description"; Text[100])
        {
            Caption = 'Description';
        }
        field(7; "Quantity"; Decimal)
        {
            Caption = 'Quantity';
        }
        field(8; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
        }
        field(9; "Capitalisation Type"; Enum "E3 Capitalisation Type")
        {
            Caption = 'Capitalisation Type';

            trigger OnValidate()
            var
                SplitLine: Record "E3 Capitalization Line";
                TypeLockedErr: Label 'Capitalisation Type cannot be changed after the line has been split.';
            begin
                if "Capitalisation Type" = xRec."Capitalisation Type" then
                    exit;

                SplitLine.SetRange("Receipt No.", "Receipt No.");
                SplitLine.SetRange("GRN Line No.", "GRN Line No.");
                SplitLine.SetFilter("Split Sequence", '>0');
                if Split or ("Split Sequence" <> 0) or not SplitLine.IsEmpty() then
                    Error(TypeLockedErr);
                TestField("Reference Asset No.", '');

                "Units to Create" := 0;
                case "Capitalisation Type" of
                    "Capitalisation Type"::"Many to One":
                        "Units to Create" := 1;
                    "Capitalisation Type"::"One to Many":
                        if (Quantity > 0) and (Quantity = Round(Quantity, 1)) then
                            "Units to Create" := Quantity;
                end;
            end;
        }
        field(10; "Assets Group Code"; Code[20])
        {
            Caption = 'Assets Group Code';
        }
        field(11; "Assets Group"; Text[100])
        {
            Caption = 'Assets Group';
        }
        field(12; "Unit Code"; Code[20])
        {
            Caption = 'Unit Code';
        }
        field(13; "Dept Code"; Code[20])
        {
            Caption = 'Dept Code';
        }
        field(14; "Location Code"; Code[10])
        {
            Caption = 'Location Code';
        }
        field(15; "Vendor Code"; Code[20])
        {
            Caption = 'Vendor Code';
        }
        field(16; "Vendor Name"; Text[100])
        {
            Caption = 'Vendor Name';
        }
        field(17; "Receipt Date"; Date)
        {
            Caption = 'Receipt Date';
        }
        field(18; "Challan No."; Code[35])
        {
            Caption = 'Challan No.';
        }
        field(19; "Challan Date"; Date)
        {
            Caption = 'Challan Date';
        }
        field(20; "Invoice No."; Code[35])
        {
            Caption = 'Invoice No.';
        }
        field(21; "Invoice Date"; Date)
        {
            Caption = 'Invoice Date';
        }
        field(22; "Order No."; Code[20])
        {
            Caption = 'Order No.';
        }
        field(23; "Split"; Boolean)
        {
            Caption = 'Split';
        }
        field(24; "Units to Create"; Integer)
        {
            Caption = 'Units to Create';
            MinValue = 0;
        }
        field(25; "Cumulative Start"; Integer)
        {
            Caption = 'Cumulative Start';
            MinValue = 0;
        }
        field(26; "Group Line Check"; Boolean)
        {
            Caption = 'Group Line Check';
            FieldClass = FlowField;
            CalcFormula = exist("E3 Asset Group Line" where(Code = field("Assets Group Code"), "Unit Code" = field("Unit Code")));
            Editable = false;
        }
        field(27; "Line Amount (INR)"; Decimal)
        {
            Caption = 'Line Amount (INR)';
            AutoFormatType = 1;
        }
        field(28; "Status"; Enum "E3 Capitalization Status")
        {
            Caption = 'Status';
        }
        field(29; "Split Sequence"; Integer)
        {
            Caption = 'Split Sequence';
            Editable = false;
            BlankZero = true;
        }
        field(30; "Reference Asset No."; Code[20])
        {
            Caption = 'Reference Asset No.';
            //Editable = false;
            TableRelation = "Fixed Asset"."No.";
            trigger OnValidate()
            begin
                UpdateAssetsCardName();
            end;

        }
        field(31; "Get Capitalization Line"; Boolean)
        {
            Caption = 'Got Capitalization Line';
            Editable = false;
        }
        field(32; "Capitalization Date"; Date)
        {
            Caption = 'Capitalization Date (Put to Use Date)';
            DataClassification = CustomerContent;
        }
        field(33; "Serial No."; Text[50])
        {
            Caption = 'Serial No.';
            ToolTip = 'Specifies the fixed asset''s serial number.';
            DataClassification = CustomerContent;
            OptimizeForTextSearch = true;
            trigger OnValidate()
            begin
                CheckDuplicateSerialNo();
            end;
        }
        field(34; "Model No."; Text[50])
        {
            Caption = 'Model No.';
            DataClassification = CustomerContent;
        }
        field(35; "Nature Of Asset"; Enum E3NatureOfAsset)
        {
            Caption = 'Nature of Asset';
            DataClassification = CustomerContent;
        }
        field(36; "FA Location Code"; Code[10])
        {
            Caption = 'FA Location Code';
            ToolTip = 'Specifies the location, such as a building, where the fixed asset is located.';
            DataClassification = CustomerContent;
            TableRelation = "FA Location";
        }
        field(38; "Criticality Type"; Enum "E3 Criticality Type")
        {
            Caption = 'Criticality Type';
            DataClassification = CustomerContent;
        }
        field(39; "FA Class Code"; Code[10])
        {
            Caption = 'FA Class Code';
            ToolTip = 'Specifies the class that the fixed asset belongs to.';
            TableRelation = "FA Class";
        }
        field(40; "Depreciation Book Code"; Code[10])
        {
            Caption = 'Depreciation Book Code';
            ToolTip = 'Specifies the code for the depreciation book to which the line will be posted if you have selected Fixed Asset in the Type field for this line.';
            NotBlank = true;
            TableRelation = "Depreciation Book";
        }
        field(41; "FA Posting Group"; Code[20])
        {
            Caption = 'FA Posting Group';
            ToolTip = 'Specifies which posting group is used for the depreciation book when posting fixed asset transactions.';
            TableRelation = "FA Posting Group";
        }
        field(42; "Gen. Prod. Posting Group"; Code[10])
        {
            Caption = 'Gen. Prod. Posting Group';
            dataClassification = ToBeClassified;
            TableRelation = "Gen. Product Posting Group";
        }
        field(43; "Depreciation Years"; Decimal)
        {
            Caption = 'Depreciation Years';
            MinValue = 0;
        }
        field(46; "Building Code"; Code[20])
        {
            Caption = 'Building Code';
            DataClassification = CustomerContent;
            TableRelation = "E3 Building Type".Code;

            trigger OnValidate()
            var
                BuildingType: Record "E3 Building Type";
            begin
                Rec."Building Name" := '';

                if Rec."Building Code" <> '' then
                    if BuildingType.Get(Rec."Building Code") then
                        Rec."Building Name" := BuildingType.Description;
            end;
        }
        field(47; "Room/Ward No."; Code[20])
        {
            Caption = 'Room/Ward No.';
            DataClassification = CustomerContent;
            TableRelation = "E3 Room/Ward Type".Code;

            trigger OnValidate()
            var
                RoomWardType: Record "E3 Room/Ward Type";
            begin
                Rec."Room/Ward Name" := '';

                if Rec."Room/Ward No." <> '' then
                    if RoomWardType.Get(Rec."Room/Ward No.") then
                        Rec."Room/Ward Name" := RoomWardType.Description;
            end;
        }
        field(48; "Custodian ID"; Code[20])
        {
            Caption = 'Custodian ID';
            DataClassification = CustomerContent;
            TableRelation = "E3 Custodian Type".Code;

            trigger OnValidate()
            var
                CustodianType: Record "E3 Custodian Type";
            begin
                Rec."Custodian Name" := '';
                Rec."Name (Head of Department)" := '';

                if Rec."Custodian ID" <> '' then
                    if CustodianType.Get(Rec."Custodian ID") then begin
                        Rec."Custodian Name" := CustodianType.Description;
                        Rec."Name (Head of Department)" := CustodianType."Name (Head of Department)";
                    end;
            end;
        }
        field(49; "Custodian Name"; Text[100])
        {
            Caption = 'Custodian Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50; "Name (Head of Department)"; Text[100])
        {
            Caption = 'Name (Head of Department)';
            DataClassification = CustomerContent;
        }
        field(51; "Building Name"; Text[100])
        {
            Caption = 'Building Name';
            DataClassification = CustomerContent;
        }
        field(52; "Room/Ward Name"; Text[100])
        {
            Caption = 'Room/Ward Name';
            DataClassification = CustomerContent;
        }
        field(53; "Sub Location"; Text[100])
        {
            Caption = 'Sub Location';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                UpdateAssetsCardName();
            end;

        }
        field(54; "Assets Name"; Text[200])
        {
            Caption = 'Assets Name';
            DataClassification = CustomerContent;
        }
        field(55; "Asset Item Group"; Code[20])
        {
            Caption = 'Asset Item Group';
            DataClassification = CustomerContent;
            TableRelation = "E3 Asset Item Group".Code;
        }
        field(56; "Asset Item Category"; Code[20])
        {
            Caption = 'Asset Item Category';
            DataClassification = CustomerContent;
            TableRelation = "E3 Asset Item Category".Code
        where("Asset Item Group" = field("Asset Item Group"));
            trigger OnValidate()
            begin
                UpdateAssetsCardName();
            end;

        }
        field(57; "Asset Item Name Group"; Code[20])
        {
            Caption = 'Asset Item Name Group';
            DataClassification = CustomerContent;
            TableRelation = "E3 Asset Item Name Group".Code
        where("Asset Item Category" = field("Asset Item Category"));
        }
        field(58; "Asset Item Sub Group"; Code[20])
        {
            Caption = 'Asset Item Sub Group';
            DataClassification = CustomerContent;
            TableRelation = "E3 Asset Item Sub Group".Code
        where("Asset Item Name Group" = field("Asset Item Name Group"));
        }

    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(ReceiptLine; "Receipt No.", "GRN Line No.", "Split Sequence")
        {
            Unique = true;
        }
        key(SerialNo; "Serial No.")
        {
        }
    }

    trigger OnInsert()
    begin
        TestField("Receipt No.");
        TestField("GRN Line No.");
        CheckDuplicateSerialNo();
    end;

    trigger OnModify()
    begin
        if "Serial No." <> xRec."Serial No." then
            CheckDuplicateSerialNo();
    end;

    local procedure CheckDuplicateSerialNo()
    var
        ExistingLine: Record "E3 Capitalization Line";
        DuplicateSerialNoErr: Label 'Serial No. %1 is already used on capitalization line %2.', Comment = '%1 = serial number, %2 = entry number';
    begin
        if ("Serial No." = '') or IsTemporary() then
            exit;

        ExistingLine.LockTable();
        ExistingLine.SetRange("Serial No.", "Serial No.");
        ExistingLine.SetFilter("Entry No.", '<>%1', "Entry No.");
        if ExistingLine.FindFirst() then
            Error(DuplicateSerialNoErr, "Serial No.", ExistingLine."Entry No.");
    end;

    local procedure UpdateAssetsCardName()
    var
        AssetItemNameGroup: Record "E3 Asset Item Name Group";
        GeneratedName: Text;
    begin
        if ("Reference Asset No." = '') or ("Sub Location" = '') or
           ("Asset Item Name Group" = '')
        then
            exit;

        if not AssetItemNameGroup.Get("Asset Item Name Group") then
            exit;

        if AssetItemNameGroup.Description = '' then
            exit;

        GeneratedName := StrSubstNo('%1/%2/%3/%4/%5',
            CompanyName(),
            "Reference Asset No.",
            "Sub Location",
            AssetItemNameGroup.Description,
            Date2DMY(WorkDate(), 3));

        "Assets Name" := CopyStr(GeneratedName, 1, MaxStrLen("Assets Name"));
    end;

    procedure SplitIntoUnits()
    var
        SourceLine: Record "E3 Capitalization Line";
        UnitLine: Record "E3 Capitalization Line";
        NextSequence: Integer;
        UnitsToInsert: Integer;
        UnitIndex: Integer;
        UnitCost: Decimal;
        AllocatedAmount: Decimal;
        PreviousAllocatedAmount: Decimal;
        InvalidSplitErr: Label 'Select an original One to Many line with a whole quantity greater than 1.';
    begin
        SourceLine.LockTable();
        SourceLine.Get("Entry No.");
        SourceLine.TestField("Reference Asset No.", '');
        if (SourceLine."Capitalisation Type" <> SourceLine."Capitalisation Type"::"One to Many") or
           (SourceLine."Split Sequence" <> 0) or (SourceLine.Quantity <= 1) or
           (SourceLine.Quantity <> Round(SourceLine.Quantity, 1))
        then
            Error(InvalidSplitErr);

        UnitLine.SetCurrentKey("Receipt No.", "GRN Line No.", "Split Sequence");
        UnitLine.SetRange("Receipt No.", SourceLine."Receipt No.");
        UnitLine.SetRange("GRN Line No.", SourceLine."GRN Line No.");
        if UnitLine.FindLast() then
            NextSequence := UnitLine."Split Sequence";
        UnitLine.Reset();

        UnitsToInsert := SourceLine.Quantity - 1;

        UnitCost := SourceLine."Line Amount (INR)" / SourceLine.Quantity;
        for UnitIndex := 1 to UnitsToInsert do begin
            AllocatedAmount := Round(UnitCost * UnitIndex, 0.01);
            UnitLine.TransferFields(SourceLine, false);
            UnitLine."Serial No." := '';
            UnitLine."Entry No." := 0;
            UnitLine."Split Sequence" := NextSequence + UnitIndex;
            UnitLine.Quantity := 1;
            UnitLine."Units to Create" := 1;
            UnitLine."Cumulative Start" := 0;
            UnitLine."Line Amount (INR)" := AllocatedAmount - PreviousAllocatedAmount;
            UnitLine.Split := true;
            UnitLine.Status := UnitLine.Status::"Split Prepared";
            UnitLine.Insert(true);
            PreviousAllocatedAmount := AllocatedAmount;
        end;

        SourceLine.Quantity := 1;
        SourceLine."Units to Create" := 1;
        SourceLine."Cumulative Start" := 0;
        SourceLine."Line Amount (INR)" -= PreviousAllocatedAmount;
        SourceLine.Split := true;
        SourceLine.Status := SourceLine.Status::"Split Prepared";
        SourceLine.Modify(true);
        Rec := SourceLine;
    end;

}
