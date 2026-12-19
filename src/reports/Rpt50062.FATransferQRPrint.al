report 50062 "FA Transfer QR Code Print"
{
    ApplicationArea = All;
    Caption = 'Fixed Asset Transfer QR Code Print';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/reports/Rpt50062.FATransferQRPrint.rdl';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(AssetTransfer; "E3 Fixed Asset Transfer")
        {
            DataItemTableView = sorting("Entry No.") where("Fixed Assets No" = filter(<> ''));
            RequestFilterFields = "Entry No.", "Fixed Assets No";

            column(Assets_Name; "Assets Name")
            {
            }
            column(QR_Code; QRCodeImage)
            {
            }

            trigger OnAfterGetRecord()
            var
                SwissQRHelper: Codeunit "Swiss QR Code Helper";
                TempBlob: Codeunit "Temp Blob";
                Base64Convert: Codeunit "Base64 Convert";
                QRCodeStream: InStream;
            begin
                SwissQRHelper.GenerateQRCodeImage("Fixed Assets No", TempBlob);
                TempBlob.CreateInStream(QRCodeStream);
                QRCodeImage := Base64Convert.ToBase64(QRCodeStream);
            end;
        }
    }

    var
        QRCodeImage: Text;
}
