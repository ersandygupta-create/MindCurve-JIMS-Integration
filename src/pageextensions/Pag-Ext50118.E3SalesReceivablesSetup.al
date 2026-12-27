pageextension 50118 "E3 Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    layout
    {
        addlast(General)
        {
            field("Skip Cr. Memo Ref. Inv. Check"; Rec."Skip Cr. Memo Ref. Inv. Check")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether to skip reference invoice verification and the reference invoice check during sales credit memo posting.';
            }
        }
    }
}
