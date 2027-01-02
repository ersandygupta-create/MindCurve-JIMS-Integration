page 50282 "E3 Asset Transfer"
{
    Caption = 'Asset Transfer To Location';
    PageType = List;
    SourceTable = "E3 Fixed Asset Transfer";
    SourceTableView = where(IsPosted = filter(false));
    ApplicationArea = All;
    UsageCategory = Lists;
    InsertAllowed = true;
    ModifyAllowed = true;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the transfer entry number.';
                }
                field("Transfer Date"; Rec."Transfer Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the transfer date.';
                }
                field("Fixed Assets No"; Rec."Fixed Assets No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the fixed asset number.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the business unit dimension code.';
                }
                field("From FA Location Code"; Rec."From FA Location Code")
                {
                    ApplicationArea = All;
                    Visible = false;
                    Editable = false;
                    ToolTip = 'Specifies the source fixed asset location code.';
                }
                field("From FA Location Name"; Rec."From FA Location Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the source fixed asset location name.';
                }
                field("From Building Code"; Rec."From Building Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source building code.';
                }
                field("From Building Name"; Rec."From Building Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source building name.';
                }
                field("From Room/Ward No. Code"; Rec."From Room/Ward No. Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source room or ward code.';
                }
                field("From Room/Ward No. Name"; Rec."From Room/Ward No. Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source room or ward name.';
                }
                field("To Building Code"; Rec."To Building Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination building code.';
                }
                field("To Building Name"; Rec."To Building Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination building name.';
                }
                field("To Room/Ward No. Code"; Rec."To Room/Ward No. Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination room or ward code.';
                }
                field("To Room/Ward No. Name"; Rec."To Room/Ward No. Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination room or ward name.';
                }
                field("To FA Location Code"; Rec."To FA Location Code")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the destination fixed asset location code.';
                }
                field("To FA Location Name"; Rec."To FA Location Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the destination fixed asset location name.';
                }
                field("From Department"; Rec."From Department")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source department.';
                }
                field("To Department"; Rec."To Department")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination department.';
                }
                field("From Custodian Code"; Rec."From Custodian Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source custodian code.';
                }
                field("From Custodian Name"; Rec."From Custodian Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source custodian name.';
                }
                field("Name (Head of Department)"; Rec."Name (Head of Department)")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source head of department name.';
                }
                field("To Custodian Code"; Rec."To Custodian Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination custodian code.';
                }
                field("To Custodian Name"; Rec."To Custodian Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination custodian name.';
                }
                field("To Name (Head of Department)"; Rec."To Name (Head of Department)")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination head of department name.';
                }
                field("Assets Name"; Rec."Assets Name")
                {
                    ApplicationArea = All;
                    Caption = 'Asset Name';
                    Visible = true;
                    ToolTip = 'Specifies the asset name.';
                }
                field("Asset Sticker Name"; Rec."Asset Sticker Name")
                {
                    ApplicationArea = All;
                    Caption = 'Asset Sticker Name';
                    Visible = true;
                    ToolTip = 'Specifies the asset name.';
                }
                field("Indent Booklet No."; Rec."Indent Booklet No.")
                {
                    ApplicationArea = All;
                    Caption = 'Indent Booklet No.';
                    ToolTip = 'Specifies the Indent Booklet No.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Update Fixed Asset")
            {
                ApplicationArea = All;
                Caption = 'Update Fixed Asset';
                Image = UpdateDescription;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Update the fixed asset with the destination details and open the QR code label report for printing.';

                trigger OnAction()
                var
                    FixedAsset: Record "Fixed Asset";
                    AssetTransfer: Record "E3 Fixed Asset Transfer";
                begin
                    if Rec.IsPosted then
                        Error('This Fixed Asset Transfer is already posted and cannot be modified.');

                    if Rec."Fixed Assets No" = '' then
                        Error('Please select a Fixed Asset No.');

                    Rec.TestField("Assets Name");

                    if not FixedAsset.Get(Rec."Fixed Assets No") then
                        Error('Fixed Asset %1 does not exist.', Rec."Fixed Assets No");

                    FixedAsset.Validate("Building Code", Rec."To Building Code");
                    FixedAsset.Validate("Room/Ward No.", Rec."To Room/Ward No. Code");
                    FixedAsset.Validate("Custodian ID", Rec."To Custodian Code");
                    FixedAsset.Validate("Global Dimension 2 Code", Rec."To Department");
                    FixedAsset."Custodian Name" := Rec."To Custodian Name";
                    FixedAsset."Name (Head of Department)" := Rec."To Name (Head of Department)";

                    FixedAsset.Modify(true);
                    Rec.IsPosted := true;
                    Rec.Modify(true);

                    AssetTransfer.SetRange("Entry No.", Rec."Entry No.");
                    Commit();
                    CurrPage.Update(false);
                    Report.RunModal(Report::"FA Transfer QR Code Print", true, false, AssetTransfer);
                end;
            }
        }
    }
}
