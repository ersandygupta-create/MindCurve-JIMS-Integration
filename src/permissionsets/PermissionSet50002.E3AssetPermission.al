permissionset 50002 "E3 Asset Management"
{
    Assignable = true;
    Caption = 'HIS Permission Sets', MaxLength = 30;
    Permissions =
        table "E3 Asset Group Header" = X,
        tabledata "E3 Asset Group Header" = RIMD,
        table "E3 Asset Group Line" = X,
        tabledata "E3 Asset Group Line" = RIMD,
        tabledata "Dimension Value" = R,
        tabledata "FA Subclass" = R,
        tabledata "No. Series" = R,
        page "E3 Asset Group List" = X,
        page "E3 Asset Group Card" = X,
        page "E3 Asset Group Lines" = X,
        table "E3 Capitalization Line" = X,
        tabledata "E3 Capitalization Line" = RIMD,
        page "E3 Capitalization Lines" = X,
        table "E3 Category Type" = X,
        tabledata "E3 Category Type" = RIMD,
        page "E3 Category Type List" = X,
        table "E3 Subcategory Type L1" = X,
        tabledata "E3 Subcategory Type L1" = RIMD,
        page "E3 Subcategory Type L1 List" = X,
        table "E3 Manufacturer Type" = X,
        tabledata "E3 Manufacturer Type" = RIMD,
        page "E3 Manufacturer Type List" = X;
}
