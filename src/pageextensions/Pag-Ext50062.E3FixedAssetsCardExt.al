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
                    trigger OnValidate()
                    begin
                        Rec.UpdateAssetsCardName();
                        CurrPage.Update(false);
                    end;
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

                    trigger OnValidate()
                    begin
                        Rec."Asset Item Sub Group" := '';
                        Rec.UpdateAssetsCardName();
                        CurrPage.Update(false);
                    end;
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
                }
                field("Assets Name"; Rec."Assets Name")
                {
                    ApplicationArea = All;
                    Caption = 'Assets Card Name';
                    ToolTip = 'Specifies the asset name.';
                }
            }
        }
        addafter("FA Attributes")
        {
            group(Attributes)
            {
                field("Category Type"; Rec."Category Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the category type of the fixed asset.';
                }
                field("Subcategory Type Level1"; Rec."Subcategory Type Level1")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the subcategory type level 1 of the fixed asset.';
                }
                field("Subcategory Type Level2"; Rec."Subcategory Type Level2")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the subcategory type level 2 of the fixed asset.';
                }
                field("Manufacturer Code"; Rec."Manufacturer Code")
                {
                    ApplicationArea = All;
                    Caption = 'Manufacturer Code';
                    ToolTip = 'Specifies the manufacturer code.';
                }
                field("Criticality Type"; Rec."Criticality Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Criticality Type.';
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
}