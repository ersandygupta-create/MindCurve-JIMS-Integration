report 50027 "Fixed Assets QR Code Print"
{
    ApplicationArea = All;
    Caption = 'Reprint Asset Sticker';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/reports/Rpt50027.FAQRCodePrint.rdl';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(AssetTransfer; "E3 Fixed Asset Transfer")
        {
            DataItemTableView = sorting("Entry No.") where("Fixed Assets No" = filter(<> ''), "Asset Sticker Name" = filter(<> ''));
            RequestFilterFields = "Entry No.", "Fixed Assets No";

            column(Assets_Name; "Asset Sticker Name")
            {
            }
            column(QR_Code; QRCodeImage)
            {
            }

            trigger OnAfterGetRecord()
            var
                FixedAsset: Record "Fixed Asset";
                SwissQRHelper: Codeunit "Swiss QR Code Helper";
                TempBlob: Codeunit "Temp Blob";
                Base64Convert: Codeunit "Base64 Convert";
                QRCodeStream: InStream;
                QRCodeText: Text;
            begin
                QRCodeText := "Fixed Assets No";
                FixedAsset.SetLoadFields(Description);
                if FixedAsset.Get("Fixed Assets No") then
                    if FixedAsset.Description <> '' then
                        QRCodeText := StrSubstNo('%1-%2', "Fixed Assets No", FixedAsset.Description);

                SwissQRHelper.GenerateQRCodeImage(QRCodeText, TempBlob);
                TempBlob.CreateInStream(QRCodeStream);
                QRCodeImage := Base64Convert.ToBase64(QRCodeStream);
            end;

        }
    }

    var
        QRCodeImage: Text;
}
