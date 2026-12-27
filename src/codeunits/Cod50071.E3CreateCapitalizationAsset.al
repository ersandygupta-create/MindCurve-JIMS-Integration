codeunit 50071 "E3 Create Capital. Asset Mgmt."
{
    procedure CreateAsset(CapitalizationLine: Record "E3 Capitalization Line")
    var
        SourceLine: Record "E3 Capitalization Line";
        AssetGroupLine: Record "E3 Asset Group Line";
        FixedAsset: Record "Fixed Asset";
        FASubclass: Record "FA Subclass";
        NoSeries: Codeunit "No. Series";
        AssetDescription: Text[100];
        AssetNoExistsErr: Label 'Fixed asset %1 already exists. Check No. Sequence %2 before creating a fixed asset for capitalization line %3.', Comment = '%1 = asset number, %2 = number series, %3 = capitalization entry number';
        NewAssetNo: Code[20];
        MissingGroupErr: Label 'Set up asset group %1 for unit %2 before creating a fixed asset.', Comment = '%1 = asset group code, %2 = unit code';
        InvalidTypeErr: Label 'Select One to Many or Many to One before creating a fixed asset.';
        SplitRequiredErr: Label 'Split the One to Many line into quantity-one lines before creating fixed assets.';
        InvalidQuantityErr: Label 'The capitalization line must have a positive quantity.';
    begin
        SourceLine.LockTable();
        SourceLine.Get(CapitalizationLine."Entry No.");
        if SourceLine."Reference Asset No." <> '' then begin
            FixedAsset.Get(SourceLine."Reference Asset No.");
            //UpdateAssetName(FixedAsset);
            FixedAsset.Modify(true);
            exit;
        end;

        if SourceLine.Quantity <= 0 then
            Error(InvalidQuantityErr);

        if not (SourceLine."Capitalisation Type" in [SourceLine."Capitalisation Type"::"One to Many",
                                                     SourceLine."Capitalisation Type"::"Many to One"])
        then
            Error(InvalidTypeErr);
        if (SourceLine."Capitalisation Type" = SourceLine."Capitalisation Type"::"One to Many") and
           (SourceLine.Quantity <> 1)
        then
            Error(SplitRequiredErr);
        if not AssetGroupLine.Get(SourceLine."Assets Group Code", SourceLine."Unit Code") then
            Error(MissingGroupErr, SourceLine."Assets Group Code", SourceLine."Unit Code");
        AssetGroupLine.TestField("No. Sequence");
        AssetGroupLine.TestField("FA Sub Class");
        FASubclass.Get(AssetGroupLine."FA Sub Class");

        AssetDescription := AssetGroupLine."Default Assets Name";
        if AssetDescription = '' then
            AssetDescription := SourceLine.Description;

        NewAssetNo := NoSeries.GetNextNo(AssetGroupLine."No. Sequence", WorkDate());
        if FixedAsset.Get(NewAssetNo) then
            Error(AssetNoExistsErr, NewAssetNo, AssetGroupLine."No. Sequence", SourceLine."Entry No.");

        FixedAsset.Init();
        FixedAsset."No." := NewAssetNo;
        FixedAsset."No. Series" := AssetGroupLine."No. Sequence";
        FixedAsset.Validate(Description, AssetDescription);
        FixedAsset.Validate("FA Class Code", FASubclass."FA Class Code");
        FixedAsset.Validate("FA Subclass Code", FASubclass.Code);
        FixedAsset."Receipt No." := SourceLine."Receipt No.";
        FixedAsset.Validate("Serial No.", SourceLine."Serial No.");
        FixedAsset.Validate("Model No.", SourceLine."Model No.");
        FixedAsset.Validate("Location Code", SourceLine."Location Code");
        FixedAsset.Validate("Building Code", SourceLine."Building Code");
        FixedAsset.Validate("Room/Ward No.", SourceLine."Room/Ward No.");
        FixedAsset.Validate("Custodian ID", SourceLine."Custodian ID");
        FixedAsset.Validate("Custodian Name", SourceLine."Custodian Name");
        FixedAsset.Validate("Name (Head of Department)", SourceLine."Name (Head of Department)");
        FixedAsset.Validate("Building Name", SourceLine."Building Name");
        FixedAsset.Validate("Room/Ward Name", SourceLine."Room/Ward Name");
        FixedAsset.Validate("Sub Location", SourceLine."Sub Location");
        FixedAsset.Validate("Asset Item Group", SourceLine."Asset Item Group");
        FixedAsset.Validate("Asset Item Category", SourceLine."Asset Item Category");
        FixedAsset.Validate("Asset Item Name Group", SourceLine."Asset Item Name Group");
        FixedAsset.Validate("Asset Item Sub Group", SourceLine."Asset Item Sub Group");
        FixedAsset.Validate("Vendor Code", SourceLine."Vendor Code");
        FixedAsset.Validate("Vendor Name", SourceLine."Vendor Name");
        FixedAsset.Validate("Challan No.", SourceLine."Challan No.");
        FixedAsset.Validate("Challan Date", SourceLine."Challan Date");
        FixedAsset."Assets Name" := SourceLine."Assets Name";
        //FixedAsset."Gen. Prod. Posting Group" := SourceLine."Gen. Prod. Posting Group";
        FixedAsset.Insert(true);

        FixedAsset.Validate("Global Dimension 1 Code", SourceLine."Unit Code");
        FixedAsset.Validate("Global Dimension 2 Code", SourceLine."Dept Code");
        //UpdateAssetName(FixedAsset);
        FixedAsset.Modify(true);

        SetDepreciationStartingDate(FixedAsset."No.", SourceLine, FASubclass."Default FA Posting Group");

        SourceLine.Validate("Reference Asset No.", FixedAsset."No.");
        SourceLine.Status := SourceLine.Status::"Card Created";
        SourceLine.Modify(true);
    end;

    // local procedure UpdateAssetName(var FixedAsset: Record "Fixed Asset")
    // var
    //     AssetItemNameGroup: Record "E3 Asset Item Name Group";
    //     GLSetup: Record "General Ledger Setup";
    //     DepartmentDimensionValue: Record "Dimension Value";
    //     AssetName: Text;
    //     DepartmentName: Text;
    // begin
    //     AssetName := FixedAsset.Description;
    //     if FixedAsset."Asset Item Name Group" <> '' then
    //         if AssetItemNameGroup.Get(FixedAsset."Asset Item Name Group") then
    //             if AssetItemNameGroup.Description <> '' then
    //                 AssetName := AssetItemNameGroup.Description;

    //     if FixedAsset."Global Dimension 2 Code" <> '' then begin
    //         GLSetup.Get();
    //         if DepartmentDimensionValue.Get(GLSetup."Global Dimension 2 Code", FixedAsset."Global Dimension 2 Code") then
    //             DepartmentName := DepartmentDimensionValue.Name;
    //     end;

    //     FixedAsset.Validate("Assets Name", CopyStr(
    //         StrSubstNo('%1/%2/%3/%4/%5 (%6)', CompanyName(), DepartmentName, AssetName,
    //             FixedAsset."No.", Date2DMY(WorkDate(), 3), UpperCase(FixedAsset."Serial No.")),
    //         1, MaxStrLen(FixedAsset."Assets Name")));

    // end;

    local procedure SetDepreciationStartingDate(AssetNo: Code[20]; SourceLine: Record "E3 Capitalization Line"; DefaultPostingGroup: Code[20])
    var
        FASetup: Record "FA Setup";
        FADepreciationBook: Record "FA Depreciation Book";
        BookCode: Code[10];
        PostingGroup: Code[20];
    begin
        if SourceLine."Capitalization Date" = 0D then
            exit;

        BookCode := SourceLine."Depreciation Book Code";
        if BookCode = '' then begin
            FASetup.Get();
            FASetup.TestField("Default Depr. Book");
            BookCode := FASetup."Default Depr. Book";
        end;

        if FADepreciationBook.Get(AssetNo, BookCode) then begin
            FADepreciationBook.Validate("Depreciation Starting Date", SourceLine."Capitalization Date");
            FADepreciationBook.Modify(true);
            exit;
        end;

        PostingGroup := SourceLine."FA Posting Group";
        if PostingGroup = '' then
            PostingGroup := DefaultPostingGroup;

        FADepreciationBook.Init();
        FADepreciationBook.Validate("FA No.", AssetNo);
        FADepreciationBook.Validate("Depreciation Book Code", BookCode);
        FADepreciationBook.Validate("FA Posting Group", PostingGroup);
        FADepreciationBook.Validate("Depreciation Starting Date", SourceLine."Capitalization Date");
        FADepreciationBook.Validate("No. of Depreciation Years", SourceLine."Depreciation Years");
        FADepreciationBook.Insert(true);
    end;


}
