codeunit 50073 "E3 Pharmacy Sale Document"
{
    Access = Internal;
    TableNo = "E3 Pharmacy Sale Header";

    trigger OnRun()
    var
        PharmacySalesPosting: Codeunit "E3 Pharmacy Sales Posting";
    begin
        PharmacySalesPosting.InitSalesInvoice(Rec."Entry Type", Rec."Document Type", Rec."Document Number");
    end;
}
