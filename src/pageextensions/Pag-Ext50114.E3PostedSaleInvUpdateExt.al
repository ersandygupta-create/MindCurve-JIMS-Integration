using Microsoft.Sales.History;

pageextension 50114 "Posted Invoice IsSent Update" extends "Posted Sales Inv. - Update"
{
    layout
    {
        addlast(Content)
        {
            group(JIMSIntegration)
            {
                Caption = 'JIMS Integration';

                field(JIMSIsSent; IsSentToSave)
                {
                    ApplicationArea = All;
                    Caption = 'Is Sent';
                    Editable = true;

                    trigger OnValidate()
                    begin
                        IsSentEdited := true;
                    end;
                }
                field(JIMSSync; SyncToSave)
                {
                    ApplicationArea = All;
                    Caption = 'Sync';
                    Editable = true;

                    trigger OnValidate()
                    begin
                        SyncEdited := true;
                    end;
                }

            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        if not IsSentEdited then
            IsSentToSave := Rec.IsSent;
        if not SyncEdited then
            SyncToSave := Rec.Sync;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        SaveIsSentOnClose := IsSentEdited and
            ((CloseAction = Action::OK) or (CloseAction = Action::LookupOK));
        SaveSyncOnClose := SyncEdited and
        ((CloseAction = Action::OK) or (CloseAction = Action::LookupOK));
        exit(true);
    end;

    trigger OnClosePage()
    var
        SaleInvoiceManagement: Codeunit "E3 Sale Invoice Cons. Mgmt.";
    begin
        if SaveIsSentOnClose then begin
            SaleInvoiceManagement.UpdateIsSent(Rec."No.", IsSentToSave);
            Rec.IsSent := IsSentToSave;
        end;
        if SaveSyncOnClose then begin
            SaleInvoiceManagement.UpdateSync(Rec."No.", SyncToSave);
            Rec.Sync := SyncToSave;
        end;
    end;

    var
        IsSentToSave: Boolean;
        IsSentEdited: Boolean;
        SaveIsSentOnClose: Boolean;
        SyncToSave: Boolean;
        SyncEdited: Boolean;
        SaveSyncOnClose: Boolean;

}
