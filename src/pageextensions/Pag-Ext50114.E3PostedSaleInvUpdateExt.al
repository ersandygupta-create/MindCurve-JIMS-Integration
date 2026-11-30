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
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        if not IsSentEdited then
            IsSentToSave := Rec.IsSent;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        SaveIsSentOnClose := IsSentEdited and
            ((CloseAction = Action::OK) or (CloseAction = Action::LookupOK));
        exit(true);
    end;

    trigger OnClosePage()
    var
        SaleInvoiceManagement: Codeunit "E3 Sale Invoice Cons. Mgmt.";
    begin
        if not SaveIsSentOnClose then
            exit;

        SaleInvoiceManagement.UpdateIsSent(Rec."No.", IsSentToSave);
        Rec.IsSent := IsSentToSave;
    end;

    var
        IsSentToSave: Boolean;
        IsSentEdited: Boolean;
        SaveIsSentOnClose: Boolean;
}
