page 50284 "E3 Item Application Cleanup"
{
    ApplicationArea = All;
    Caption = 'Item Application Entry Cleanup';
    PageType = List;
    SourceTable = "Item Application Entry";
    UsageCategory = Administration;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Permissions = tabledata "Item Application Entry" = d;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the item application entry number.';
                }
                field("Item Ledger Entry No."; Rec."Item Ledger Entry No.")
                {
                    ToolTip = 'Specifies the item ledger entry associated with this application.';
                }
                field("Inbound Item Entry No."; Rec."Inbound Item Entry No.")
                {
                    ToolTip = 'Specifies the inbound item ledger entry.';
                }
                field("Outbound Item Entry No."; Rec."Outbound Item Entry No.")
                {
                    ToolTip = 'Specifies the outbound item ledger entry.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ToolTip = 'Specifies the quantity applied between the item ledger entries.';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the posting date of the application.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DeleteSelectedEntries)
            {
                Caption = 'Delete Selected Entries';
                Image = Delete;
                ToolTip = 'Permanently deletes the selected item application entries.';

                trigger OnAction()
                var
                    SelectedEntry: Record "Item Application Entry";
                    ConfirmDeleteLbl: Label 'Permanently delete %1 selected item application entries? This can affect inventory quantities and costing.', Comment = '%1 = number of selected entries';
                begin
                    CurrPage.SetSelectionFilter(SelectedEntry);
                    if SelectedEntry.IsEmpty() then
                        exit;

                    if not Confirm(ConfirmDeleteLbl, false, SelectedEntry.Count()) then
                        exit;

                    SelectedEntry.DeleteAll(true);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(DeleteSelectedEntriesPromoted; DeleteSelectedEntries)
            {
            }
        }
    }
}
