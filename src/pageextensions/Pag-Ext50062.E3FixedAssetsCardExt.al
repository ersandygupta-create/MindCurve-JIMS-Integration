pageextension 50062 "E3 HIS Fixed Assets Card" extends "Fixed Asset Card"
{
    layout

    {
        addafter("Serial No.")
        {
            field("Model No."; Rec."Model No.")
            {
                ApplicationArea = All;
                Caption = 'Model No.';
                Style = StrongAccent;
                StyleExpr = true;
                ToolTip = 'Specifies the value of the Model No. field.';
            }
        }
        addlast(Content)
        {
            group("FA Attributes")
            {
                Caption = 'JIMS Attributes';
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                    ToolTip = 'Specifies a value BU Code field.';
                }
                field("Sub Location"; Rec."Sub Location")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a value Sub Location field.';
                }
                field("Asset Item Group"; Rec."Asset Item Group")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the asset item group.';
                    ShowMandatory = true;
                    Lookup = true;

                    trigger OnValidate()
                    begin
                        Rec."Asset Item Category" := '';
                        Rec."Asset Item Name Group" := '';
                        Rec."Asset Item Sub Group" := '';
                    end;
                }
                field("Asset Item Category"; Rec."Asset Item Category")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the asset item category.';
                    Lookup = true;

                    trigger OnValidate()
                    begin
                        Rec."Asset Item Name Group" := '';
                        Rec."Asset Item Sub Group" := '';
                    end;
                }
                field("Asset Item Name Group"; Rec."Asset Item Name Group")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the asset item name group.';
                    Lookup = true;

                    // trigger OnValidate()
                    // begin
                    //     Rec."Asset Item Sub Group" := '';
                    //     Rec.UpdateAssetsCardName();
                    //     CurrPage.Update(false);
                    // end;
                }
                field("Asset Item Sub Group"; Rec."Asset Item Sub Group")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the asset item sub group.';
                    Lookup = true;
                }
                field("Building Code"; Rec."Building Code")
                {
                    ApplicationArea = All;
                    Caption = 'Building Code';
                    //Editable = false;
                    ToolTip = 'Specifies the building code.';
                }
                field("Building Name"; Rec."Building Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the building name.';
                }
                field("Room/Ward No."; Rec."Room/Ward No.")
                {
                    ApplicationArea = All;
                    Caption = 'Room/Ward No.';
                    //Editable = false;
                    ToolTip = 'Specifies the room or ward number.';
                }
                field("Room/Ward Name"; Rec."Room/Ward Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Caption = 'Floor Name';
                    ToolTip = 'Specifies the room or ward name.';
                }
                field("Custodian ID"; Rec."Custodian ID")
                {
                    ApplicationArea = All;
                    Caption = 'Custodian ID';
                    //Editable = false;
                    ToolTip = 'Specifies the custodian ID.';
                }
                field("Custodian Name"; Rec."Custodian Name")
                {
                    ApplicationArea = All;
                    Caption = 'Primary Staff Name';
                    Editable = false;
                    ToolTip = 'Specifies the custodian name.';
                }
                field("Name (Head of Department)"; Rec."Name (Head of Department)")
                {
                    ApplicationArea = All;
                    Caption = 'Incharge/HOD Name';
                    Editable = false;
                    ToolTip = 'Specifies the name of the head of department.';
                }
                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    Caption = 'User Department';
                    ToolTip = 'Specifies a value dept code field.';

                    // trigger OnValidate()
                    // begin
                    //     Rec.UpdateAssetsCardName();
                    //     CurrPage.Update(false);
                    // end;
                }
                field("Assets Name"; Rec."Assets Name")
                {
                    ApplicationArea = All;
                    Caption = 'Assets Card Name';
                    ToolTip = 'Specifies the asset name.';
                }
                field("Receipt No."; Rec."Receipt No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the number of the involved entry or record, according to the specified number series.';
                }
                field("Vendor Code"; Rec."Vendor Code")
                {
                    ApplicationArea = All;
                    Caption = 'Vendor Code';
                    Editable = false;
                    ToolTip = 'Specifies the vendor code.';
                }

                field("Vendor Name"; Rec."Vendor Name")
                {
                    ApplicationArea = All;
                    Caption = 'Vendor Name';
                    Editable = false;
                    ToolTip = 'Specifies the vendor name.';
                }
                field("Challan No."; Rec."Challan No.")
                {
                    ApplicationArea = All;
                    Caption = 'Challan No.';
                    Editable = false;
                    ToolTip = 'Specifies the challan number.';
                }
                field("Challan Date"; Rec."Challan Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Caption = 'Challan Date';
                    ToolTip = 'Specifies the challan date.';
                }
            }
            part("Fixed Asset Transfer List"; "E3 Fixed Asset Transfer List")
            {
                ApplicationArea = All;
                Caption = 'Fixed Asset Transfer';
                SubPageLink = "Fixed Assets No" = field("No.");

            }
        }
        addlast(factboxes)
        {
            part(QRFactBox; "FA QR Code")
            {
                ApplicationArea = All;
                Caption = 'QR Code';
                SubPageLink = "No." = FIELD("No.");
            }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(PrintFAQRCode)
            {
                ApplicationArea = All;
                Caption = 'Reprint Asset Sticker';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Reprints the sticker for the current transfer line on this fixed asset.';

                trigger OnAction()
                var
                    SelectedTransfer: Record "E3 Fixed Asset Transfer";
                    AssetTransfer: Record "E3 Fixed Asset Transfer";
                    SelectTransferErr: Label 'Select a saved transfer line for this fixed asset before reprinting its sticker.';
                begin
                    CurrPage."Fixed Asset Transfer List".Page.GetRecord(SelectedTransfer);
                    if (Rec."No." = '') or (not AssetTransfer.Get(SelectedTransfer."Entry No.")) then
                        Error(SelectTransferErr);
                    if AssetTransfer."Fixed Assets No" <> Rec."No." then
                        Error(SelectTransferErr);

                    AssetTransfer.TestField("Asset Sticker Name");
                    AssetTransfer.SetRange("Entry No.", AssetTransfer."Entry No.");
                    AssetTransfer.SetRange("Fixed Assets No", Rec."No.");
                    Report.Run(Report::"Fixed Assets QR Code Print", false, false, AssetTransfer);
                end;
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        if (Rec."No." = '') or (Rec."Assets Name" <> '') or Rec.IsTemporary() then
            exit;

        if not Rec.WritePermission() then
            exit;

        // Rec.UpdateAssetsCardName();
        // if Rec."Assets Name" <> '' then
        //     Rec.Modify(true);
    end;

    trigger OnAfterGetRecord()
    var
        SwissQRHelper: Codeunit "Swiss QR Code Helper";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        FileName: Text;
    begin
        if (Rec."No." <> '') then begin
            SwissQRHelper.GenerateQRCodeImage(Rec.GetQRCodeCaption(), TempBlob);
            if TempBlob.HasValue() then begin
                FileName := Rec."Assets Name" + '_QRCode.png';
                TempBlob.CreateInStream(InS);
                Clear(Rec."QR Code");
                Rec."QR Code".ImportStream(InS, FileName, 'image/png');

                Rec.Modify(false);
            end;
        end;
    end;



}
