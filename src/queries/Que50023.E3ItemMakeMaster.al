query 50023 "E3 Item Make Master"
{
    APIGroup = 'apiHIS';
    APIPublisher = 'mindcurve';
    APIVersion = 'v2.0';
    Caption = 'E3ItemMakeMaster';
    EntityName = 'e3ItemMakeMaster';
    EntitySetName = 'e3ItemMakeMaster';
    QueryType = API;

    elements
    {
        dataitem(Item_Make_Master; "E3 Item Make Master")
        {
            column(code; Code) { }
            column(companyName; "Company Name") { }
            column(localEmail; LocalEmail) { }
            column(regEmail; RegEmail) { }
            column(natEmail; NatEmail) { }
            column(email; Email) { }
        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}