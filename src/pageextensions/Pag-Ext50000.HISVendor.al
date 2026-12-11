pageextension 50000 "E3 HIS Vendor Card" extends "Vendor Card"
{
    layout
    {
        modify(General)
        {
            Editable = IsPageEditable;
        }
        modify("Address & Contact")
        {
            Editable = IsPageEditable;
        }
        modify(Invoicing)
        {
            Editable = IsPageEditable;
        }
        modify(Payments)
        {
            Editable = IsPageEditable;
        }
        modify(Receiving)
        {
            Editable = IsPageEditable;
        }
        modify("Tax Information")
        {
            Editable = IsPageEditable;
        }
        addlast(General)
        {
            field("E3 HIS Code"; Rec."E3 HIS Code")
            {
                tooltip = 'Specifies the value of the HIS Code field';
                ApplicationArea = All;
                Editable = false;
                Style = StrongAccent;
                StyleExpr = true;
            }
            field("E3 MSME Type"; Rec."E3 MSME Type")
            {
                tooltip = 'Specifies the value of the MSME Type field';
                ApplicationArea = All;
                Editable = true;
                Style = StrongAccent;
                StyleExpr = true;
            }
            field("MSME No."; Rec."E3 MSME No.")
            {
                ApplicationArea = All;
                Editable = true;
                Style = StrongAccent;
                StyleExpr = true;
                ToolTip = 'Specifies the value of the MSME No. field';
            }
            field("E3 Auto E-Mail"; Rec."E3 Auto E-Mail")
            {
                tooltip = 'Specifies the value of the Auto E-Mail field';
                ApplicationArea = All;
                Style = StrongAccent;
                StyleExpr = true;
            }
            field("DL No."; Rec."DL No.")
            {
                ApplicationArea = All;
                toolTip = 'Specifies the value of the DL No. field';
            }
        }
        addafter(Name)
        {
            field("Name2"; Rec."Name 2")
            {
                ApplicationArea = All;
                Caption = 'Name 2';
                ToolTip = 'Specifies the value of the Name 2 field';
            }

        }
        addlast(Content)
        {
            group("E3 Vendor Attributes")
            {
                Caption = 'Vendor Attributes';
                Editable = IsPageEditable;
                field("Beneficiary Name"; Rec."Beneficiary Name")
                {
                    ApplicationArea = all;
                    ToolTip = 'Beneficiary Name';
                }
                field("Bank Integration"; Rec."Bank Integration")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Bank Integration Enabled';
                    ToolTip = 'Indicates whether bank integration is enabled for this vendor.';
                }
                field("Payment Advice E-mail"; Rec."Payment Advice E-mail")
                {
                    ApplicationArea = All;
                    Caption = 'Cc Payment Advice Email';
                    ToolTip = 'Specifies the value of the Payment Advice E-mail field';
                }
                field("Order Email"; Rec."Order Email")
                {
                    Caption = 'Order Email';
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Order E-mail field';
                }
                field("Send Order Email"; Rec."Send Order Email")
                {
                    Caption = 'Send Order Email';
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Send Order E-mail field';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies a value of approval status field.';
                }
            }
        }
    }
    actions
    {
        addafter(PayVendor)
        {
            action(CreateOrderAddress)
            {
                ApplicationArea = All;
                Caption = 'Generate Order Address';
                ToolTip = 'Generate Order Address';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Create;
                Visible = AllowOrderAddressInsert;
                trigger OnAction()

                begin
                    GenerateOrderAddress(Rec);
                end;
            }
            action(SyncLog)
            {
                Caption = 'HIS Sync Logs';
                ToolTip = 'HIS System Sync Logs.';
                Image = Log;
                ApplicationArea = all;
                RunObject = page "E3 API Supplier Update Logs";
                RunPageLink = "No." = field("No.");
                RunPageMode = View;
            }
        }
        addafter(PayVendor)
        {
            action("Vendor NotePad Report")
            {
                tooltip = 'Generate Vendor Payment Report in Notepad format.';
                ApplicationArea = Basic, Suite;
                image = Report;
                Caption = 'Vendor Payment Report_N';
                //  Image = xmlport;
                RunObject = xmlport "Vendor Payment Report_N";
                RunPageMode = Edit;
            }
            action("Vendor Excel Report")
            {
                tooltip = 'Generate Vendor Payment Report in Excel format.';
                ApplicationArea = Basic, Suite;
                Caption = 'Vendor Payment Report_Excel';
                Image = Report;
                RunObject = report "Vendor Payment Report";
                RunPageMode = Edit;
            }
            action(MarkAsCreated)
            {
                ApplicationArea = All;
                Caption = 'Reopen';
                ToolTip = 'Change the Vendor status from Approved to Created.';
                Image = ReOpen;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = (Rec.Status = Rec.Status::Approved) and not VendorInsertPermission;
                trigger OnAction()
                begin
                    if Rec.Status <> Rec.Status::Approved then
                        Error('Only Approved vendors can be marked as Created.');

                    Rec.Status := Rec.Status::Created;
                    Rec.Modify(true);

                    CurrPage.Update(false);

                    Message('Vendor status has been changed to Created.');
                end;
            }
        }
    }
    procedure GenerateOrderAddress(var VendorRec: Record Vendor)
    begin
        PurchPayable.Get();
        if (PurchPayable."E3 Order Address Number" <> '') then begin
            OrderAddress.Reset();
            OrderAddress.SetRange("Vendor No.", VendorRec."No.");
            if OrderAddress.Find('-') then begin
                if Confirm('Do you want to create a new Order Address for Vendor %1?', false, VendorRec."No.") then begin
                    OrderAddress.Code := NoSeqMgmt.GetNextNo(PurchPayable."E3 Order Address Number");
                    OrderAddress."Vendor No." := VendorRec."No.";
                    OrderAddress.Address := '';
                    OrderAddress."Address 2" := '';
                    OrderAddress."ARN No." := '';
                    OrderAddress.City := '';
                    OrderAddress.State := '';
                    OrderAddress."GST Registration No." := '';
                    OrderAddress."Country/Region Code" := '';
                    State.Get(VendorRec."State Code");
                    OrderAddress.Name := VendorRec.Name + '-' + State."State Code (GST Reg. No.)";
                    OrderAddress."Name 2" := VendorRec."Name 2";
                    OrderAddress."Post Code" := '';
                    OrderAddress."Phone No." := '';
                    OrderAddress."E-Mail" := '';
                    OrderAddress.Insert();
                    CurrPage.Update(false);
                    Message('Order Address generated for Vendor %1.', VendorRec."No.");
                end;

            end
            else begin
                OrderAddress.Code := NoSeqMgmt.GetNextNo(PurchPayable."E3 Order Address Number");
                OrderAddress."Vendor No." := VendorRec."No.";
                OrderAddress.Address := VendorRec.Address;
                OrderAddress."Address 2" := VendorRec."Address 2";
                OrderAddress."ARN No." := VendorRec."ARN No.";
                OrderAddress.City := VendorRec.City;
                OrderAddress.State := VendorRec."State Code";
                OrderAddress."GST Registration No." := VendorRec."GST Registration No.";
                OrderAddress."Country/Region Code" := VendorRec."Country/Region Code";
                State.Get(VendorRec."State Code");
                OrderAddress.Name := VendorRec.Name;// + '-' + State."State Code (GST Reg. No.)";
                OrderAddress."Name 2" := VendorRec."Name 2";
                OrderAddress."Post Code" := VendorRec."Post Code";
                OrderAddress."Phone No." := VendorRec."Phone No.";
                OrderAddress."E-Mail" := VendorRec."E-Mail";
                OrderAddress.Insert();
                CurrPage.Update();
                Message('Order Address generate for Vendor %1.', VendorRec."No.");
            end;
        end else
            Error('Order Address Number sequence is not found in Purchase & Payble Setup.');

    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Rec.ValidateGSTVendorType();
        exit(true);
    end;

    trigger OnOpenPage()
    begin
        CheckVendorInsertPermission();
        CheckOrderAddressPermission();
    end;

    trigger OnAfterGetRecord()
    begin
        UpdateEditableState();
        CheckVendorInsertPermission();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        UpdateEditableState();
    end;

    var
        IsPageEditable: Boolean;
        VendorInsertPermission: Boolean;

    local procedure UpdateEditableState()
    begin
        IsPageEditable :=
            (Rec.Status <> Rec.Status::Approved) and
            (Rec.Status <> Rec.Status::"Pending Approval");
    end;

    local procedure CheckOrderAddressPermission()
    var
        UserSetup: Record "User Setup";
    begin
        AllowOrderAddressInsert := false;

        if UserSetup.Get(UserId()) then
            AllowOrderAddressInsert := UserSetup."Order Address Insert";
    end;

    local procedure CheckVendorInsertPermission()
    var
        UserSetup: Record "User Setup";
    begin
        VendorInsertPermission := false;

        if UserSetup.Get(UserId()) then
            VendorInsertPermission := UserSetup."Vendor Insert";
    end;


    var
        OrderAddress: Record "Order Address";
        State: Record State;
        PurchPayable: Record "Purchases & Payables Setup";
        NoSeqMgmt: Codeunit "No. Series";

        AllowOrderAddressInsert: Boolean;

}
