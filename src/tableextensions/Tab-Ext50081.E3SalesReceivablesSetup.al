tableextension 50081 "E3 Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    fields
    {
        field(50000; "Skip Cr. Memo Ref. Inv. Check"; Boolean)
        {
            Caption = 'Skip Sales Credit Memo Reference Invoice Validation';
            DataClassification = CustomerContent;
        }
    }
}
