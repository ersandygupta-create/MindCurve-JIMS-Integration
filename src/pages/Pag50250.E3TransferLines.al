page 50250 "E3 Transfer Lines"
{
    PageType = ListPart;
    SourceTable = "E3 Transfer Line";
    Caption = 'Transfer Lines';
    ApplicationArea = All;
    DelayedInsert = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {

                field("D365 Item Code"; Rec."D365 Item Code")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the D365 item code.';
                }
                field("Item Name"; Rec."Item Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the item name.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the transfer quantity.';
                }
                field("Batch No."; Rec."Batch No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the batch number.';
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the transfer entry type.';
                    Editable = false;
                }
                field("Entry Number"; Rec."Entry Number")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the transfer validation key.';
                    Editable = false;
                }
                field("Entry Date"; Rec."Entry Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the transfer date.';
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the document type.';
                }
                field("Document Number"; Rec."Document Number")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the transfer document number.';
                }
                field("Business Unit"; Rec."Business Unit")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the business unit.';
                }
                field("Legal Entity"; Rec."Legal Entity")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the legal entity.';
                }
                field("Line Number"; Rec."Line Number")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the transfer line number.';
                }
                field("D365 From Department Code"; Rec."D365 From Department Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source department code.';
                }
                field("D365 From Department Name"; Rec."D365 From Department Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source department name.';
                }
                field("D365 To Department Code"; Rec."D365 To Department Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination department code.';
                }
                field("D365 To Department Name"; Rec."D365 To Department Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination department name.';
                }
                field("Item Type"; Rec."Item Type")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the item type.';
                }
                field("D365 Unit Code"; Rec."D365 Unit Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the unit code.';
                }
                field("Unit Name"; Rec."Unit Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the unit name.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DeleteSelected)
            {
                ApplicationArea = All;
                Caption = 'Delete Selected';
                Image = DeleteRow;
                ToolTip = 'Deletes the selected transfer lines.';
                Visible = ShowDeleteTransferEntries;

                trigger OnAction()
                var
                    SelectedTransferLine: Record "E3 Transfer Line";
                    TransferLine: Record "E3 Transfer Line";
                begin
                    if not CanDeleteTransferEntries() then
                        Error(DeleteTransferEntriesErr);

                    CurrPage.SetSelectionFilter(SelectedTransferLine);
                    if SelectedTransferLine.IsEmpty() then
                        exit;
                    if not Confirm(DeleteSelectedLinesQst, false) then
                        exit;

                    if SelectedTransferLine.FindSet(true) then
                        repeat
                            TransferLine := SelectedTransferLine;
                            TransferLine.Delete(true);
                        until SelectedTransferLine.Next() = 0;

                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        ShowDeleteTransferEntries := CanDeleteTransferEntries();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        TransferLine: Record "E3 Transfer Line";
    begin
        if Rec.GetFilter("Entry Type") <> '' then
            Rec.Validate("Entry Type", Rec.GetRangeMin("Entry Type"));

        if Rec.GetFilter("Entry Number") <> '' then
            Rec.Validate("Entry Number", Rec.GetRangeMin("Entry Number"));

        TransferLine.Reset();
        TransferLine.SetRange("Entry Type", Rec."Entry Type");
        TransferLine.SetRange("Entry Number", Rec."Entry Number");
        TransferLine.SetCurrentKey("Entry Type", "Entry Number", "Line Number");

        if TransferLine.FindLast() then
            Rec."Line Number" := TransferLine."Line Number" + 10000
        else
            Rec."Line Number" := 10000;
    end;

    local procedure CanDeleteTransferEntries(): Boolean
    var
        UserSetup: Record "User Setup";
    begin
        if UserSetup.Get(UserId()) then
            exit(UserSetup."Delete Transfer Entries");
    end;

    var
        ShowDeleteTransferEntries: Boolean;
        DeleteSelectedLinesQst: Label 'Delete the selected transfer lines?';
        DeleteTransferEntriesErr: Label 'Enable Delete Transfer Entries in User Setup to delete transfer entries.';

}