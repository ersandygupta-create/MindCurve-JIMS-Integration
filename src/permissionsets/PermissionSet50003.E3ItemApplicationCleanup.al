permissionset 50003 "E3 Item Apl. Cleanup"
{
    Assignable = true;
    Caption = 'Item Application Cleanup';
    Permissions =
        page "E3 Item Application Cleanup" = X,
        tabledata "Item Application Entry" = Rd;
}
