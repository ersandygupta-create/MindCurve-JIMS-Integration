codeunit 50064 "E3 Indent Status SO Mgmt."
{
    TableNo = "Job Queue Entry";
    trigger OnRun()
    var
        IndentLineToProcess: Record "E3 Indent Line";
    begin
        if not E3APISetup.Get() then
            exit;

        if not E3APISetup."Integration Enabled" then
            exit;

        if not E3APISetup."Indent Status API Enabled" then
            exit;

        IndentLineToProcess.Reset();
        IndentLineToProcess.SetRange(IsSent, false);
        IndentLineToProcess.SetRange("SO Created", true);
        IndentLineToProcess.SetFilter("SNo.", '<>%1', 0);

        if IndentLineToProcess.FindSet(true) then
            repeat
                if IsSalesOrderReleased(IndentLineToProcess) then begin
                    ClearLastError();
                    SendIndentLineSODetails(IndentLineToProcess);
                end;

            until IndentLineToProcess.Next() = 0;
    end;


    var
        E3APISetup: Record "E3 Integration API Setup";
        IndentLine: Record "E3 Indent Line";
        EntryNoText: Text;

    procedure SendIndentLineSODetails(var IndentLineUpdateLog: Record "E3 Indent Line"): Boolean
    var
        HttpWebClient: HttpClient;
        HttpWebContent: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestMessage: HttpRequestMessage;
        ResponseMessage: HttpResponseMessage;
        RootObj: JsonObject;
        ItemArray: JsonArray;
        ItemObj: JsonObject;
        ResponseRoot: JsonObject;
        ResponseArray: JsonArray;
        ResponseToken: JsonToken;
        ChildObj: JsonObject;
        CJToken: JsonToken;
        IndentLineToMarkSent: Record "E3 Indent Line";
        ReqPayload: Text;
        JsonResponse: Text;
        ResponseMsg: Text;
        J: Integer;
        HasData: Boolean;
    begin
        if not E3APISetup.Get() then
            exit(false);

        if not E3APISetup."Integration Enabled" then
            exit(false);

        if not E3APISetup."Indent Status API Enabled" then
            exit(false);

        if not IsSalesOrderReleased(IndentLineUpdateLog) then
            exit(false);

        E3APISetup.TestField("Indent Status API");

        Clear(ItemArray);
        HasData := false;

        IndentLine.Reset();
        IndentLine.SetRange("Document No.", IndentLineUpdateLog."Document No.");
        IndentLine.SetRange("SNo.", IndentLineUpdateLog."SNo.");
        IndentLine.SetRange("SO Created", true);
        IndentLine.SetRange(IsSent, false);

        if IndentLine.FindSet() then
            repeat
                if (IndentLine."SNo." <> 0) and IsSalesOrderReleased(IndentLine) then begin
                    Clear(ItemObj);

                    EntryNoText := Format(IndentLine."Entry No.");

                    if CopyStr(
                        EntryNoText,
                        1,
                        StrLen(IndentLine."Shortcut Dimension 1 Code")
                    ) = IndentLine."Shortcut Dimension 1 Code" then
                        EntryNoText :=
                            CopyStr(
                                EntryNoText,
                                StrLen(IndentLine."Shortcut Dimension 1 Code") + 1
                            );

                    ItemObj.Add('docId', EntryNoText);
                    ItemObj.Add('v_SNo', IndentLine."SNo.");
                    ItemObj.Add('businessUnitCode', IndentLine."Shortcut Dimension 1 Code");
                    ItemObj.Add('itemCode', IndentLine."No.");
                    ItemObj.Add('dm_itemCode', 0);
                    ItemObj.Add('status', 'Completed');

                    ItemObj.Add(
                        'remark',
                        Format(IndentLine."Requested Qty") + ' Indent Sales Order Qty');

                    ItemObj.Add('uom', IndentLine."Unit of Measure");

                    // Send Decimal as JSON number
                    ItemObj.Add('qty', IndentLine."Requested Qty" * IndentLine."Qty Per Purch. Unit of Measure");

                    ItemObj.Add('indentnumber', IndentLine."Document No.");
                    ItemObj.Add('indentserialnumber', Format(IndentLine."Entry No."));

                    ItemArray.Add(ItemObj);
                    HasData := true;
                end;
            until IndentLine.Next() = 0;

        if not HasData then
            exit(false);

        Clear(RootObj);

        // Include both only if required by the API request model
        RootObj.Add('inputarray', ItemArray);
        RootObj.Add('header', ItemArray);

        RootObj.WriteTo(ReqPayload);

        if GuiAllowed then
            Message('Request:\%1', ReqPayload);

        HttpWebContent.WriteFrom(ReqPayload);

        HttpWebContent.GetHeaders(ContentHeaders);
        ContentHeaders.Clear();
        ContentHeaders.Add('Content-Type', 'application/json');

        RequestMessage.Content := HttpWebContent;
        RequestMessage.SetRequestUri(E3APISetup."Indent Status API");
        RequestMessage.Method := 'POST';

        if not HttpWebClient.Send(RequestMessage, ResponseMessage) then begin
            IndentLineUpdateLog.IsSent := false;
            IndentLineUpdateLog.Response :=
                CopyStr(
                    'HTTP request failed.',
                    1,
                    MaxStrLen(IndentLineUpdateLog.Response));
            IndentLineUpdateLog.Modify(true);
            exit(false);
        end;

        ResponseMessage.Content.ReadAs(JsonResponse);

        if GuiAllowed then
            Message('Response:\%1', JsonResponse);

        IndentLineUpdateLog.Response :=
            CopyStr(
                JsonResponse,
                1,
                MaxStrLen(IndentLineUpdateLog.Response));

        if ResponseMessage.IsSuccessStatusCode then begin
            Clear(ResponseRoot);
            ResponseRoot.ReadFrom(JsonResponse);

            if ResponseRoot.SelectToken(
                'd365_IndentStatusStatus',
                ResponseToken) then begin

                Clear(ResponseArray);
                ResponseToken.AsArray().WriteTo(JsonResponse);
                ResponseArray.ReadFrom(JsonResponse);

                for J := 0 to ResponseArray.Count - 1 do begin
                    ResponseArray.Get(J, ResponseToken);
                    ChildObj := ResponseToken.AsObject();

                    Clear(ResponseMsg);
                    if ChildObj.SelectToken('errorMsg', CJToken) then
                        ResponseMsg := CJToken.AsValue().AsText();

                    if ResponseMsg = 'Created Successfully' then begin
                        // The request contains all pending sales-order lines for
                        // this document/serial number. Mark the whole batch sent
                        // so the job queue does not submit it again per sibling.
                        IndentLineToMarkSent.Reset();
                        IndentLineToMarkSent.SetRange(
                            "Document No.", IndentLineUpdateLog."Document No.");
                        IndentLineToMarkSent.SetRange(
                            "SNo.", IndentLineUpdateLog."SNo.");
                        IndentLineToMarkSent.SetRange("SO Created", true);
                        IndentLineToMarkSent.SetRange(IsSent, false);

                        if IndentLineToMarkSent.FindSet(true) then
                            repeat
                                if (IndentLineToMarkSent."SNo." <> 0) and IsSalesOrderReleased(IndentLineToMarkSent) then begin
                                    IndentLineToMarkSent.IsSent := true;
                                    IndentLineToMarkSent.Response :=
                                        CopyStr(
                                            ResponseMsg,
                                            1,
                                            MaxStrLen(IndentLineToMarkSent.Response));
                                    IndentLineToMarkSent.Modify(true);
                                end;
                            until IndentLineToMarkSent.Next() = 0;
                        exit(true);
                    end;
                end;
            end;

            IndentLineUpdateLog.IsSent := false;
            IndentLineUpdateLog.Response :=
                CopyStr(
                    JsonResponse,
                    1,
                    MaxStrLen(IndentLineUpdateLog.Response));
            IndentLineUpdateLog.Modify(true);
            exit(false);
        end else begin
            IndentLineUpdateLog.IsSent := false;
            IndentLineUpdateLog.Response :=
                CopyStr(
                    JsonResponse,
                    1,
                    MaxStrLen(IndentLineUpdateLog.Response));
            IndentLineUpdateLog.Modify(true);
            exit(false);
        end;
    end;

    local procedure IsSalesOrderReleased(IndentLine: Record "E3 Indent Line"): Boolean
    var
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
    begin
        if not IndentLine."SO Created" then
            exit(false);

        if IndentLine."Sales Order No." = '' then
            exit(false);

        if not SalesHeader.Get(SalesHeader."Document Type"::Order, IndentLine."Sales Order No.") then
            exit(false);

        exit(SalesHeader.Status = SalesHeader.Status::Released);

        SalesInvoiceHeader.SetRange("Order No.", IndentLine."Sales Order No.");
        exit(not SalesInvoiceHeader.IsEmpty());

    end;

}
