pageextension 50111 "E3 Fixed Asset List Ext" extends "Fixed Asset List"
{
    layout
    {
        modify("Responsible Employee")
        {
            Visible = false;
        }

        addafter(Description)
        {
            field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
            {
                ToolTip = 'Dept Code';
                ApplicationArea = All;
            }
            field("Custodian ID"; Rec."Custodian ID")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the custodian assigned to the fixed asset.';
            }
            field("Custodian Name"; Rec."Custodian Name")
            {
                ApplicationArea = All;
                Editable = false;
                ToolTip = 'Specifies the name of the custodian assigned to the fixed asset.';
            }
            field("Name (Head of Department)"; Rec."Name (Head of Department)")
            {
                ApplicationArea = All;
                Caption = 'Name (Head of Department)';
                Editable = false;
                ToolTip = 'Specifies the description from the Custodian Type setup.';
            }
        }
    }

    actions
    {
        addafter("C&opy Fixed Asset")
        {
            action("E3 Fixed Asset Transfer")
            {
                ApplicationArea = All;
                Caption = 'Fixed Asset Transfer';
                Image = TransferOrder;
                ToolTip = 'Open the Fixed Asset Transfer List.';
                RunObject = page "E3 Fixed Asset Transfer List";
            }
        }
    }
}
