query 50016 "Purchase Line"
{
    APIGroup = 'apiHIS';
    APIPublisher = 'mindcurve';
    APIVersion = 'v2.0';
    Caption = 'purchaseLine';
    EntityName = 'purchaseLine';
    EntitySetName = 'purchaseLine';
    QueryType = API;

    elements
    {
        dataitem(purchaseLine; "Purchase Line")
        {
            column(documentType; "Document Type") { }
            column(documentNo; "Document No.") { }
            column(buyfromVendorNo; "Buy-from Vendor No.") { }
            column(no; "No.") { }
            column(locationCode; "Location Code") { }
            column(description; Description) { }
            column(description2; "Description 2") { }
            column(quantity; Quantity) { }
            column(amount; Amount) { }
            column(amountIncludingVAT; "Amount Including VAT") { }
            column(shortcutDimension1Code; "Shortcut Dimension 1 Code") { }
            column(shortcutDimension2Code; "Shortcut Dimension 2 Code") { }
            column(orderDate; "Order Date") { }
            column(gstGroupCode; "GST Group Code") { }
            column(postingDate; "Posting Date") { }
            column(status; Status) { }
            column(lineNo; "Line No.") { }
            column(unitOfMeasure; "Unit of Measure") { }
            column(outstandingQuantity; "Outstanding Quantity") { }
            column(qtyToInvoice; "Qty. to Invoice") { }
            column(qtyToReceive; "Qty. to Receive") { }
            column(directUnitCost; "Direct Unit Cost") { }
            column(unitCostLCY; "Unit Cost (LCY)") { }
            column(lineDiscountPercent; "Line Discount %") { }
            column(lineDiscountAmount; "Line Discount Amount") { }
            column(unitPriceLCY; "Unit Price (LCY)") { }
            column(outstandingAmount; "Outstanding Amount") { }
            column(qtyRcdNotInvoiced; "Qty. Rcd. Not Invoiced") { }
            column(amtRcdNotInvoiced; "Amt. Rcd. Not Invoiced") { }
            column(quantityReceived; "Quantity Received") { }
            column(quantityInvoiced; "Quantity Invoiced") { }
            column(currencyCode; "Currency Code") { }
            column(outstandingAmountLCY; "Outstanding Amount (LCY)") { }
            column(amtRcdNotInvoicedLCY; "Amt. Rcd. Not Invoiced (LCY)") { }
            column(unitCost; "Unit Cost") { }
            column(lineAmount; "Line Amount") { }
            column(qtyPerUnitOfMeasure; "Qty. per Unit of Measure") { }
            column(unitOfMeasureCode; "Unit of Measure Code") { }
            column(quantityBase; "Quantity (Base)") { }
            column(outstandingQtyBase; "Outstanding Qty. (Base)") { }
            column(qtyToInvoiceBase; "Qty. to Invoice (Base)") { }
            column(qtyToReceiveBase; "Qty. to Receive (Base)") { }
            column(qtyRcdNotInvoicedBase; "Qty. Rcd. Not Invoiced (Base)") { }
            column(qtyReceivedBase; "Qty. Received (Base)") { }
            column(qtyInvoicedBase; "Qty. Invoiced (Base)") { }
            column(completelyReceived; "Completely Received") { }
            column(overReceiptQuantity; "Over-Receipt Quantity") { }
            column(overReceiptCode; "Over-Receipt Code") { }
            column(gstCredit; "GST Credit") { }
            column(hsnSacCode; "HSN/SAC Code") { }
            column(foc; FOC) { }
            column(gstVendorType; "GST Vendor Type") { }
            column(itemMakeCode; "Item Make Code") { }
            column(itemMakeName; "Item Make Name") { }
            column(freeQty; "Free Qty") { }
            column(sNo; "SNo.") { }
            column(mrp; MRP) { }
            column(scheme; Scheme) { }
            column(marginFix; "Margin Fix") { }
            column(includeFreeQtyInSaleRate; "Incl Free Qty in Sale Rate") { }
            column(entryNo; "Entry No.") { }
            column(marginCode; "Margin Code") { }
            column(indentLineRemarks; "Indent Line Remarks") { }
            column(lineRemarks; "Line Remarks") { }
            column(poQty; "PO Qty") { }
            column(manufacturingDate; "Manufacturing Date") { }
            column(expiryDate; "Expiry Date") { }
            column(batchNo; "Batch No.") { }
            column(challanNo; "Challan No.") { }
            column(challanDate; "Challan Date") { }
            column(purchRcptLineNo; "Purch Rcpt Line No.") { }
            column(shortCloseQty; "Short Close Qty") { }
            column(shortCloseReasonCode; "Short Close Reason") { }
            column(cancelReasonCode; "Cancel Reason") { }
            column(shortClosed; "Short Closed") { }
            column(cancelledLine; "Cancelled Line") { }
            column(cancelledLineQty; "Cancelled Line Qty") { }
            column(totalCloseQty; "Total Short Close Qty") { }
            column(systemModifiedBy; SystemModifiedBy) { }
            column(systemId; SystemId) { }
            column(systemModifiedAt; SystemModifiedAt) { }
        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}