query 50009 "E3 Indent Cancel API"
{
    APIGroup = 'apiHIS';
    APIPublisher = 'mindcurve';
    APIVersion = 'v2.0';
    Caption = 'Indent Cancel API';
    EntityName = 'indentCancelData';
    EntitySetName = 'indentCancelDatas';
    QueryType = API;

    elements
    {
        dataitem(IndentLine; "E3 Indent Line")
        {
            DataItemTableFilter = "Cancel Indent Remark" = filter(<> '');
            column(documentNo; "Document No.")
            {
            }
            column(type; Type)
            {
            }
            column(no; "No.")
            {
            }
            column(description; Description)
            {
            }
            column(unitOfMeasure; "Unit of Measure")
            {
            }
            column(indentQty; "Indent Qty")
            {
            }
            column(indentApprovedQty; "Indent Approved Qty")
            {
            }
            column(purchUnitOfMeasure; "Purch. Unit of Measure")
            {
            }
            column(qtyPerPurchUnitOfMeasure; "Qty Per Purch. Unit of Measure")
            {
            }
            column(requestedQty; "Requested Qty")
            {
            }
            column(approvedQty; "Approved Qty")
            {
            }
            column(shortQtyRequisition; "Short Qty Requisition")
            {
            }
            column(shortQtyApproved; "Short Qty Approved")
            {
            }
            column(itemMakeCode; "Item Make Code")
            {
            }
            column(itemMakeName; "Item Make Name")
            {
            }
            column(requestedReceivedDate; "Requested Received Date")
            {
            }
            column(entryNo; "Entry No.")
            {
            }
            column(sNo; "SNo.")
            {
            }
            column(buCode; "Shortcut Dimension 1 Code")
            {
            }
            column(cancelIndentRemark; "Cancel Indent Remark")
            {
            }
            column(isSent; IsSent)
            {
            }
            column(response; Response)
            {
            }
            column(systemCreatedAt; SystemCreatedAt)
            {
            }
            column(systemModifiedAt; SystemModifiedAt)
            {
            }
            column(systemCreatedBy; SystemCreatedBy)
            {
            }
            column(systemModifiedBy; SystemModifiedBy)
            {
            }

        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}