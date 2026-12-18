pageextension 50003 "E3 HIS Business Manager RC" extends "Business Manager Role Center"
{
    actions
    {
        addbefore(Action39)
        {
            group("E3 HIS Interface")
            {
                Caption = 'HIS Interface';

                group("E3 HIS Setup")
                {
                    Caption = 'Integration Setup';
                    action("E3 Setups")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Integration Setup';
                        Image = Setup;
                        RunObject = Page "E3 Integration Setup";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Integration Setup action.';
                    }
                    group("E3 Masters Setups")
                    {
                        Caption = 'Setups';
                        group(UnBilled)
                        {
                            Caption = 'UnBilled Revenue';
                            action("E3 UnBilled Setup")
                            {
                                ApplicationArea = Basic, Suite;
                                Caption = 'ServiceCode Revenue Cr';
                                Image = Setup;
                                RunObject = Page "E3 HIS UnBilled Setup";
                                RunPageMode = Create;
                                ToolTip = 'Executes the UnBilled Setup Cr action.';
                            }
                            action("E3 UnBilled Setup Dr")
                            {
                                ApplicationArea = Basic, Suite;
                                Caption = 'Service Type Dr';
                                Image = Setup;
                                RunObject = Page "E3 HIS UnBilled Setup Dr";
                                RunPageMode = Create;
                                ToolTip = 'Executes the UnBilled Setup Dr action.';
                            }
                        }
                        action("E3 MOP Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'MOP Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS MOP Revenue Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the MOP Setup action.';
                        }
                        action("E3 Payroll Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Payroll Setup';
                            Image = Setup;
                            Visible = false;
                            RunObject = Page "E3 HIS Payroll Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Payroll Setup action.';
                        }
                        action("E3 Pharmacy Setup")
                        {
                            Visible = false;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Pharmacy Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS Pharmacy Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Pharmacy Setup action.';
                        }
                        action("E3 Revenue Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Revenue Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS Revenue Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Revenue Setup action.';
                        }
                        action("E3 HIS Revenue Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'HIS Document Type Revenue Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS G/L Account Mapping";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Revenue Setup action.';
                        }
                        action("E3 Collection Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Collection Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS Collection Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Collection Setup action.';
                        }
                        action("E3 Consumption Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Consumption Setup';
                            Image = Setup;
                            Visible = false;
                            RunObject = Page "E3 HIS Consumption Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Consumption Setup action.';
                        }
                        action("E3 HIS Doctor Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Doctor Payout Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS Doctor Payout Setup";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Doctor Payout for HIS Interface.';
                        }
                        action("E3 Settlement Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Settlement Setup';
                            Image = Setup;
                            RunObject = Page "E3 HIS Settlement Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Settlement Setup action.';
                        }
                        action("E3 Payment Advice E-Mail Setups")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Payment Advice E-Mail Setups';
                            Image = Setup;
                            RunObject = Page "E3 HIS E-Mail Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Payment Advice E-Mail Setups action.';
                        }
                        action("Terms & Conditions")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Order Terms & Conditions';
                            Image = Setup;
                            runObject = Page "E3 Order Terms & Conditions";
                            runPageMode = Create;
                            ToolTip = 'Manage the Terms & Conditions for this Purchase Order.';
                        }
                        action("PO Terms & Conditions")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'PO Order Terms & Conditions';
                            Image = Setup;
                            runObject = Page "E3 PO Order Terms & Conditions";
                            runPageMode = Create;
                            ToolTip = 'Manage the PO Terms & Conditions for this Purchase Order.';
                        }
                    }
                    group("E3 HIS Mapping")
                    {
                        Caption = 'Mapping';

                        // action("E3 HIS Item Mapping")
                        // {
                        //     ApplicationArea = Basic, Suite;
                        //     Caption = 'Item Mapping';
                        //     Image = Setup;
                        //     RunObject = Page "E3 HIS Item Mapping";
                        //     RunPageMode = Create;
                        //     ToolTip = 'Executes the Item Mapping action.';
                        // }
                        action("E3 HIS UOM Mapping")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'UOM Mapping';
                            Image = Setup;
                            RunObject = Page "E3 HIS UOM Mapping";
                            RunPageMode = Create;
                            ToolTip = 'Create a new UOM Mapping for HIS Interface.';
                        }
                        action("E3 Profit Center")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Dimension Mapping';
                            Image = Setup;
                            RunObject = Page "E3 HIS Dimension Setup";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Dimension mapping for HIS Interface.';
                        }
                        action("E3 HIS Customer Mapping")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'HIS Customer Mapping';
                            Image = Setup;
                            RunObject = Page "E3 HIS Customer Mapping";
                            RunPageMode = Create;
                            ToolTip = 'Executes the HIS Customer Mapping Setups action.';
                        }
                        action(AllowedAdvanceSettlement)
                        {
                            Caption = 'Advance Settlement via Invoice';
                            ApplicationArea = All;
                            RunObject = Page "E3 Advance Settlement";
                            ToolTip = 'Specifies the Advance Settlement action.';
                        }
                    }
                    group("Allow Date")
                    {
                        Caption = 'Allow HIS Data Posting Date';
                        action("Allow Posting Date")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Allow HIS Data Posting Date';
                            Image = Setup;
                            RunObject = Page "Allow Posting Date";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Allow Posting Date action.';
                        }
                    }
                    group(SettlementSetups)
                    {
                        Caption = 'Settlement Process Setup';
                        action("E3 Settlement Process Setup")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Settlement Process Setup';
                            Image = Setup;
                            RunObject = Page "E3 Settlement Process Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Settlement Process Setup action.';
                        }
                    }
                    group(PharmacySaleSetups)
                    {
                        Caption = 'Pharmacy Sale Setup';
                        action("E3 Pharmacy Sale Setups")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Pharmacy Sale Setups';
                            Image = Setup;
                            RunObject = Page "E3 Pharmacy Sale Setup";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Pharmacy Sale Setup action.';
                        }
                    }
                }
                group("E3 HIS Masters")
                {
                    Caption = 'Master';

                    group("E3 Masters Create")
                    {
                        Caption = 'Master Create';

                        action("E3 HIS Vendor List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Vendors List';
                            Image = NewOrder;
                            RunObject = Page "E3 HIS Vendor Staging List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new HIS Vendors for items or services.';
                        }
                        action("E3 HIS Doctor List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Doctor List';
                            Image = NewOrder;
                            RunObject = Page "E3 HIS Doctor Staging List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new HIS Doctor for items or services.';
                        }
                        action("E3 HIS Customer List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Customers List';
                            Image = NewOrder;
                            RunObject = Page "E3 HIS Customer Staging List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Customers for items or services.';
                        }
                        action("E3 HIS Emplooyee List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Employees List';
                            Image = NewOrder;
                            RunObject = Page "E3 HIS Employee Staging List";
                            RunPageMode = Create;
                            ToolTip = 'Check a new Employees for Payroll Entries.';
                        }
                        action("E3 HIS items List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Items List';
                            Image = NewOrder;
                            RunObject = Page "E3 Item Master List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Item for Purchase or Sales.';
                        }
                        // action("HIS Pending items List")
                        // {
                        //     AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                        //     ApplicationArea = Basic, Suite;
                        //     Caption = 'Item Approval Level1';
                        //     Image = NewOrder;
                        //     RunObject = Page "E3 HIS Item Pending List";
                        //     RunPageMode = Create;
                        //     ToolTip = 'Create a Pending Item for Purchase or Sales.';
                        // }
                        // action("HIS Approved items List")
                        // {
                        //     AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                        //     ApplicationArea = Basic, Suite;
                        //     Caption = 'Item Approval Level2';
                        //     Image = NewOrder;
                        //     RunObject = Page "E3 HIS Item Approved List";
                        //     RunPageMode = Create;
                        //     ToolTip = 'Create a Approved Item for Purchase or Sales.';
                        // }

                    }
                    group("E3 Master Created Successfully")
                    {
                        Caption = 'Master Created Successfully';

                        action("E3 Created HIS Vendor List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Created Vendors List';
                            Image = Archive;
                            RunObject = Page "E3 Posted HIS Vend. Stg. List";
                            RunPageMode = Create;
                            ToolTip = 'Check a new Vendors for items or services.';
                        }
                        action("E3 Created HIS Doctor List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Created Doctor List';
                            Image = Archive;
                            RunObject = Page "E3 Posted HIS Doct. Stg. List";
                            RunPageMode = Create;
                            ToolTip = 'Check a new Doctor for items or services.';
                        }
                        action("E3 Created HIS Customer List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Created Customers List';
                            Image = Archive;
                            RunObject = Page "E3 Posted HIS Customer List";
                            RunPageMode = Create;
                            ToolTip = 'Check a new Customers for items or services.';
                        }
                        action("E3 Created HIS Employee List")
                        {
                            AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Created Employees List';
                            Image = Archive;
                            RunObject = Page "E3 Posted HIS Employee List";
                            RunPageMode = Create;
                            ToolTip = 'Check a new Employees for Payroll Entries.';
                        }
                        // action("E3 Created HIS items List")
                        // {
                        //     AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                        //     ApplicationArea = Basic, Suite;
                        //     Caption = 'Created Items List';
                        //     Image = Archive;
                        //     RunObject = Page "E3 Posted HIS Item List";
                        //     RunPageMode = Create;
                        //     ToolTip = 'Check a new Items for Purchase or Sales.';
                        // }
                        // action("Pending items List")
                        // {
                        //     AccessByPermission = TableData "E3 HIS Master Staging" = IMD;
                        //     ApplicationArea = Basic, Suite;
                        //     Caption = 'All Pending Items List';
                        //     Image = Archive;
                        //     RunObject = Page "E3 ALL HIS Item List";
                        //     RunPageMode = Create;
                        //     ToolTip = 'Check a Pending Items for Purchase or Sales.';
                        // }

                    }

                }
                group("API Integration Setup")
                {
                    Caption = 'API Integration Setup';

                    action("E3 Integration API Setup")
                    {
                        AccessByPermission = TableData "E3 Integration API Setup" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'API Setup';
                        Image = Setup;
                        RunObject = Page "E3 Integration API Setup";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Integration API Setup action.';
                    }
                    action(E3SupplerLogs)
                    {
                        Caption = 'Supplier Sync Logs';
                        ApplicationArea = all;
                        RunObject = page "E3 API Supplier Update Logs";
                        ToolTip = 'Executes the Supplier Sync Logs action.';
                    }
                    action(E3ItemLogs)
                    {
                        Caption = 'Item Sync Logs';
                        ApplicationArea = all;
                        RunObject = page "E3 API Item Update Log";
                        ToolTip = 'Executes the Item Sync Logs action.';
                    }
                    action("State Master")
                    {
                        AccessByPermission = TableData "E3 State Master Log" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Sync State Master Log';
                        Image = NewOrder;
                        RunObject = Page "E3 State Master Log";
                        RunPageMode = Create;
                        ToolTip = 'Check Filter State Master Master';
                    }
                    action("Department Master")
                    {
                        AccessByPermission = TableData "E3 Dimension Value Log" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Sync Department Master Log';
                        Image = NewOrder;
                        RunObject = Page "E3 Dimension Value List";
                        RunPageMode = Create;
                        ToolTip = 'Check Filter Department Master Master';
                    }
                    action("UOM")
                    {
                        AccessByPermission = TableData "E3 Unit Of Measure Update Log" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Sync Unit Of Measure Log';
                        Image = NewOrder;
                        RunObject = Page "E3 Unit Of Measure Update Log";
                        RunPageMode = Create;
                        ToolTip = 'Check Filter Unit Of Measure Master Master';
                    }

                }
                group("Item Component")
                {
                    Caption = 'Item Component';
                    action("Item Type")
                    {
                        AccessByPermission = TableData "E3 Item Type" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Type';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Type";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Master List.';
                    }
                    action("Item Model")
                    {
                        AccessByPermission = TableData "E3 Item Model Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Model';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Model Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Model List.';
                    }
                    action("Item Strength")
                    {
                        AccessByPermission = TableData "E3 Item Strength Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Strength';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Strength Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Strength List.';
                    }
                    action("Item MedicineSubcategory")
                    {
                        AccessByPermission = TableData "E3 Medicine Sub-Category Mast" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Medicine Subcategory';
                        Image = NewOrder;
                        RunObject = Page "E3 Medicine SubCategory";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Medicine Subcategory List.';
                    }
                    action("Sub Group Nature")
                    {
                        AccessByPermission = TableData "E3 Sub-Group Nature" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Sub-Group Nature';
                        Image = NewOrder;
                        RunObject = Page "E3 Sub Group Nature";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Sub-Group Nature List.';
                    }
                    action("Item Category Master")
                    {
                        AccessByPermission = TableData "E3 Item Category Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Category';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Category Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Category List.';
                    }
                    action("Item Make Master")
                    {
                        AccessByPermission = TableData "E3 Item Make Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Make';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Make Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Make List.';
                    }
                    action("Medicine Component Master")
                    {
                        AccessByPermission = TableData "E3 Medicine Component Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Medicine Component';
                        Image = NewOrder;
                        RunObject = Page "E3 Medicine Component Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Medicine Component List.';
                    }
                    action("Item Specialty Master")
                    {
                        AccessByPermission = TableData "E3 Item Speciality Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Specialty';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Speciality Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Specialty List.';
                    }
                    action("Material Category Master")
                    {
                        AccessByPermission = TableData "E3 Material Category Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Material Category';
                        Image = NewOrder;
                        RunObject = Page "E3 Material Category Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Material Category List.';
                    }
                    action("Material Type Master")
                    {
                        AccessByPermission = TableData "E3 Material Type Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Material Type';
                        Image = NewOrder;
                        RunObject = Page "E3 Material Type Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Material Type List.';
                    }
                    action("Restricted Group Master")
                    {
                        AccessByPermission = TableData "E3 Restricted Group Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Restricted Group';
                        Image = NewOrder;
                        RunObject = Page "E3 Restricted Group Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Restricted Group List.';
                    }
                    action("Medicine Composition Master")
                    {
                        AccessByPermission = TableData "E3 Medicine Composition" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Medicine Composition';
                        Image = NewOrder;
                        RunObject = Page "E3 Medicine Composition";
                        RunPageMode = Create;
                        ToolTip = 'Check Medicine Composition List.';
                    }
                    action("Sub Group Site List")
                    {
                        AccessByPermission = TableData "E3 Sub Group Site List" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Sub Group Site List';
                        Image = NewOrder;
                        RunObject = Page "E3 Sub Group Site List";
                        RunPageMode = Create;
                        ToolTip = 'Check Sub Group Site List.';
                    }
                    action("Property List")
                    {
                        AccessByPermission = TableData "E3 Property List" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Property List';
                        Image = NewOrder;
                        RunObject = Page "E3 Property List";
                        RunPageMode = Create;
                        ToolTip = 'Check Property List.';
                    }
                    action("Item Group")
                    {
                        AccessByPermission = TableData "E3 Item Group" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Group';
                        Image = NewOrder;
                        RunObject = Page "E3 Item Group";
                        RunPageMode = Create;
                        ToolTip = 'Check Item Group';
                    }
                    // action("Filter Item Type")
                    // {
                    //     AccessByPermission = TableData "E3 Filter Item Type" = R;
                    //     ApplicationArea = Basic, Suite;
                    //     Caption = 'Filter Item Type';
                    //     Image = NewOrder;
                    //     RunObject = Page "E3 Filter Item Type";
                    //     RunPageMode = Create;
                    //     ToolTip = 'Check Filter Item Type';
                    // }
                    action("Sub Group Master")
                    {
                        AccessByPermission = TableData "E3 Sub Group Master" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Sub Group';
                        Image = NewOrder;
                        RunObject = Page "E3 Sub Group Master";
                        RunPageMode = Create;
                        ToolTip = 'Check Filter Sub Group Master';
                    }
                    action("Margin Type Master")
                    {
                        AccessByPermission = TableData "E3 Margin Type" = R;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Margin Type';
                        Image = NewOrder;
                        RunObject = Page "E3 Margin Type";
                        RunPageMode = Create;
                        ToolTip = 'Check Filter Margin Type';
                    }
                }
                group("E3 HIS Collection Staging")
                {
                    Caption = 'Collection Entries';

                    action("E3 Create HIS Collection Entries")
                    {
                        AccessByPermission = TableData "E3 HIS Revenue Staging Table" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Collection Entries';
                        Image = Archive;
                        RunObject = Page "E3 HIS Revenue Stagging";
                        RunPageMode = Create;
                        ToolTip = 'Create a new Collection Entries for Companies.';
                    }
                    action("E3 Created HIS Collection Entries")
                    {
                        AccessByPermission = TableData "E3 HIS Revenue Staging Table" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Created Collection Entries';
                        Image = Archive;
                        RunObject = Page "E3 Posted HIS Rev. Stagging";
                        RunPageMode = Create;
                        ToolTip = 'Check a new Collection Entries for Companies.';
                    }

                }
                group("E3 HIS Pharmacy Staging")
                {
                    Caption = 'Pharmacy Entries';
                    Visible = false;

                    action("E3 Create HIS Pharmacy Entries")
                    {
                        AccessByPermission = TableData "E3 HIS Pharmacy Entries" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Pharmacy Entries';
                        Image = Archive;
                        RunObject = Page "E3 HIS Pharmacy Entries";
                        RunPageMode = Create;
                        ToolTip = 'Create a new Pharmacy Entries for Companies.';
                    }


                    action("E3 Created HIS Phamacy Entries")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Created Phamacy Entries';
                        Image = Archive;
                        RunObject = Page "E3 Posted HIS Pharm. Entries";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Created Phamacy Entries action.';
                    }

                }
                group("E3 HIS Consumption Staging")
                {
                    Caption = 'Consumption Entries';
                    Visible = false;

                    action("E3 Create HIS Consumption Entries")
                    {
                        AccessByPermission = TableData "E3 HIS Consumption Entries" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Consumption Entries';
                        Image = Archive;
                        RunObject = Page "E3 HIS Consumption Entries";
                        RunPageMode = Create;
                        ToolTip = 'Create a new Consumption Entries for Companies.';
                    }
                    action("E3 Created HIS Consumption Ent.")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Created Consumption Entries';
                        Image = Archive;
                        RunObject = Page "E3 Posted HIS Cons. Entries";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Created Consumption Entries action.';
                    }

                }
                group("E3 HIS Revenue Invoice Entries")
                {
                    Caption = 'Revenue Invoice Entries';
                    action("E3 HIS Revenue Invoice")
                    {
                        AccessByPermission = TableData "E3 HIS Revenue Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Revenue Invoice';
                        Image = Archive;
                        RunObject = Page "E3 HIS Revenue List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Create Revenue Invoice action.';
                    }
                    action("E3 Created HIS Revenue Invoice")
                    {
                        AccessByPermission = TableData "E3 HIS Revenue Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Image = Archive;
                        RunObject = Page "E3 Posted HIS Revenue List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Created Revenue Invoice action.';
                        Caption = 'Created Revenue Invoice';
                    }
                }
                group("E3 HIS Revenue Cancel Entries")
                {
                    Caption = 'Revenue Cancel Entries';
                    action("E3 HIS Revenue Cancel")
                    {
                        AccessByPermission = TableData "E3 HIS Revenue Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Image = Archive;
                        RunObject = Page "E3 HIS Revenue Cancel List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Revenue Cancel action.';
                        Caption = 'Create Revenue Cancel';
                    }
                    action("E3 Created HIS Revenue Cancel")
                    {
                        AccessByPermission = TableData "E3 HIS Revenue Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Image = Archive;
                        RunObject = Page "E3 HIS Posted Rev Cancel List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Created Revenue Cancel action.';
                        Caption = 'Created Revenue Cancel';
                    }
                }

                group("E3 Gate Entry")
                {
                    Caption = 'Gate Entry';

                    group("E3 Gate Entry Creation")
                    {
                        Caption = 'Gate Entry Creation';
                        action("E3 Gate Entry Outward")
                        {
                            AccessByPermission = TableData "E3 Gate Entry Header" = R;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Create Gate Entry Outward';
                            Image = Archive;
                            RunObject = Page "E3 Gate Entry Outward List";
                            RunPageMode = Create;
                            ToolTip = 'Created a Gate Entry Outward for Vendor.';
                        }
                        action("E3 Gate Entry Inward")
                        {
                            AccessByPermission = TableData "E3 Gate Entry Header" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Create Gate Entry Inward';
                            Image = Archive;
                            RunObject = Page "E3 Gate Entry Inward List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Gate Entry Inward for Vendor.';
                        }
                    }
                    group(Approval)
                    {
                        Caption = 'Gate Pass Approval';
                        action("E3 Gate Pass Approval")
                        {
                            AccessByPermission = TableData "E3 Gate Entry Header" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Gate Pass Approval';
                            Image = Archive;
                            RunObject = Page "E3 Approval Gate Pass Outward";
                            RunPageMode = Create;
                            ToolTip = 'Approval a new Gate Entry Outward';
                        }
                    }

                    group("E3 Posted Gate Entry")
                    {
                        Caption = 'Posted Gate Entry';
                        action("E3 Posted Gate Entry Inward")
                        {
                            AccessByPermission = TableData "E3 Posted Gate Entry Header" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Posted Gate Entry Inward';
                            Image = Archive;
                            RunObject = Page "E3 Posted Gate Ent Inward List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Gate Entry Inward for Vendor.';
                        }
                        action("E3 Posted Gate Entry Outward")
                        {
                            AccessByPermission = TableData "E3 Posted Gate Entry Header" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Posted Gate Entry Outward';
                            Image = Archive;
                            RunObject = Page "E3Posted Gate Ent Outward List";
                            RunPageMode = Create;
                            ToolTip = 'Create a new Gate Entry Outward for Vendor.';
                        }
                    }
                    group(GateEntryDiscard)
                    {
                        Caption = 'Gate Entry Discard';
                        action("E3 Gate Entry Discard")
                        {
                            AccessByPermission = TableData "E3 Gate Entry Header" = IMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Discard Gate Entry Outward';
                            Image = Archive;
                            RunObject = Page "E3 Discard GE Outward List";
                            RunPageMode = Create;
                            ToolTip = 'Create a Discard Gate Entry Outward.';
                        }
                    }
                }
                group(UnBilledRevenue)
                {
                    Caption = 'UnBilled Revenue Services';
                    action("UnBilled Revenue")
                    {
                        AccessByPermission = TableData "E3 UnBilled Service Revenue" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'UnBilled Revenue Creation';
                        Image = Archive;
                        RunObject = Page "E3 UnBilled Service Revenue";
                        RunPageMode = Create;
                        ToolTip = 'Create a new UnBilled Revenue Services.';
                    }
                    action("Posted UnBilled Revenue")
                    {
                        AccessByPermission = TableData "E3 UnBilled Service Revenue" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Posted UnBilled Revenue';
                        Image = Archive;
                        RunObject = Page "E3 Posted UnBilled Service";
                        RunPageMode = Create;
                        ToolTip = 'View a Posted UnBilled Revenue Services.';
                    }
                }
                group("Settlement Data Process")
                {
                    Caption = 'Settlement Data Process';
                    action("Settlement")
                    {
                        AccessByPermission = TableData "E3 Organization Receipt" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Settlement Data Process';
                        Image = Create;
                        RunObject = Page "E3 Organization Receipt List";
                        RunPageMode = Create;
                        ToolTip = 'Create a Organization Receipt List';
                    }
                    action("PosetdSettlement")
                    {
                        AccessByPermission = TableData "E3 Organization Receipt" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Posted Settlement Data';
                        Image = Create;
                        RunObject = Page "E3 Posted Org. Receipt List";
                        RunPageMode = Create;
                        ToolTip = 'Create a Organization Receipt List';
                    }
                    action("SettlSetups")
                    {
                        AccessByPermission = TableData "E3 Med PRF" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Med PRF List';
                        Image = Create;
                        RunObject = Page "E3 Med PRF List";
                        RunPageMode = Create;
                        ToolTip = 'Create a Med PRF List';
                    }
                }
            }
        }

        addlast("India Taxation")
        {
            group("Excel Report")
            {
                group("Balance Report")
                {
                    Caption = 'Balance Report';

                    action("Vendor Balance")
                    {
                        Caption = 'Vendor Balance';
                        ApplicationArea = All;
                        RunObject = Page "Vendor Balance";
                        ToolTip = 'Executes the Vendor Balance action.';
                    }
                    action("Customer Balance")
                    {
                        Caption = 'Customer Balance';
                        ApplicationArea = All;
                        RunObject = Page "Customer Balance";
                        ToolTip = 'Executes the Customer Balance action.';
                    }
                    action("Bank Balance")
                    {
                        Caption = 'Bank Balance';
                        ApplicationArea = All;
                        RunObject = Page "Bank Balance";
                        ToolTip = 'Executes the Bank Balance action.';
                    }
                    action("Employee Balance")
                    {
                        Caption = 'Employee Balance';
                        ApplicationArea = All;
                        RunObject = Page "Employee Balance";
                        ToolTip = 'Executes the Employee Balance action.';
                    }
                    action("Update UTR No./RTGS")
                    {
                        Caption = 'Update UTR No./RTGS';
                        ApplicationArea = All;
                        RunObject = Page "Update UTR No./RTGS";
                        ToolTip = 'Executes the Update UTR No./RTGS action.';
                    }
                    action("Account Ledger Excel")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Account Ledger';
                        Image = Report;
                        RunObject = report "Account Ledger Report Excel";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Account Ledger action.';
                    }
                    action("Purchase Tax Register Excel")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Tax Register';
                        Image = Report;
                        RunObject = report "Purchase Tax Register";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Purchase Tax Register action.';
                    }
                    action("Sales Tax Register Excel")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Sales Tax Register';
                        Image = Report;
                        RunObject = report "Sales Tax Register";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Sales Tax Register action.';
                    }
                }
                group("E3 Ledger Report")
                {
                    Caption = 'Ledger Report';
                    action("Voucher Print-Posted")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Voucher Print New';
                        Image = Report;
                        RunObject = report "Posted Voucher - Post Voucher";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Voucher Print-Posted action.';
                    }
                    action("Vendor Ledger Report")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Vendor Ledger Report';
                        Image = Report;
                        RunObject = report "Vendor Ledger Report";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Vendor Ledger Report action.';
                    }
                    action("Customer Ledger Report")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Customer Ledger Report';
                        Image = Report;
                        RunObject = report "Customer Ledger Report";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Customer Ledger Report action.';
                    }
                    action("Bank Reconciliation Report")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Bank Reconciliation Report';
                        Image = Report;
                        RunObject = report "Print Bank Reconciliatio Rep.";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Bank Reconciliation Report action.';
                    }
                    action("TDS Register Report")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'TDS Register Report';
                        Image = Report;
                        RunObject = report "TDS Register Report";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the TDS Register Report action.';
                    }
                    action("Vendor - Payment Advice")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Vendor - Payment Advice';
                        Image = Report;
                        RunObject = report "E3 Vendor - Payment Advice";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Vendor - Payment Advice action.';
                    }
                    action("Purchase Order Print")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Order Print';
                        Image = Report;
                        RunObject = report "Purchase Order Print";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the Purchase Order Print action.';
                    }
                    action("TCS Register")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'TCS Register';
                        Image = Report;
                        RunObject = report "TCS Register Report";
                        RunPageMode = Edit;
                        ToolTip = 'Executes the TCS Register action.';
                    }
                }
            }
        }
        addbefore(Action39)
        {
            group("E3 Asset Management")
            {
                Caption = 'Asset Management';

                action("E3 Open Asset Groups")
                {
                    AccessByPermission = tabledata "E3 Asset Group Header" = R;
                    ApplicationArea = All;
                    Caption = 'Asset Groups';
                    RunObject = page "E3 Asset Group List";
                    ToolTip = 'Open the list of asset groups.';
                }
                action("E3 Open Capitalization Lines")
                {
                    AccessByPermission = tabledata "E3 Capitalization Line" = R;
                    ApplicationArea = All;
                    Caption = 'Capitalization Lines';
                    RunObject = page "E3 Capitalization Lines";
                    ToolTip = 'Open the list of capitalization lines.';
                }
                action("E3 Start Capitalization Process")
                {
                    AccessByPermission = tabledata "E3 Capitalization Line" = R;
                    ApplicationArea = All;
                    Caption = 'Start Capitalization Process';
                    RunObject = page "Posted Purchase Receipts Capt.";
                    ToolTip = 'Start the list of capitalization Process.';
                }
                action("E3 Asset Transfer Process")
                {
                    AccessByPermission = tabledata "E3 Capitalization Line" = R;
                    ApplicationArea = All;
                    Caption = 'Asset Transfer Process';
                    RunObject = page "E3 Asset Transfer";
                    ToolTip = 'Asset the list of Transfer Process.';
                }
            }
        }
        addbefore(Action39)
        {
            group("3E Bank Pay Letter")
            {
                Caption = 'Bank Pay Letter';
                // group("Payment Process")
                // {
                //     Caption = 'Payment Process';

                action("VLE Payment Entry Selection")
                {
                    AccessByPermission = TableData "Vendor Ledger Entry" = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payment Entry Selection';
                    Image = NewOrder;
                    RunObject = Page "E3 Vendor Ledger Entries";
                    RunPageMode = Create;
                    ToolTip = 'Specify the Payment Entry Selection';
                }
                action("VLE Ready for Payment")
                {
                    AccessByPermission = TableData "Vendor Ledger Entry" = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Ready for Payment Process';
                    Image = NewOrder;
                    RunObject = Page "E3 VLE Ready for Payment";
                    RunPageMode = Create;
                    ToolTip = 'Specify the VLE Ready for Payment';
                }
                action("Bank Process Data")
                {
                    AccessByPermission = TableData "E3 Bank Integration" = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Bank Process Data';
                    Image = NewOrder;
                    RunObject = Page "E3 Exported BLE File";
                    RunPageMode = Create;
                    ToolTip = 'Specify the Exported BLE File';
                }
            }
        }


        // addbefore(Action39)
        // {
        //     group("E3 Bank Integration")
        //     {
        //         Caption = 'Payroll Integration';
        //         group("E3 Payroll Integration")
        //         {
        //             Caption = 'Payroll Integration';
        //             action("E3 Payroll Entries")
        //             {
        //                 AccessByPermission = TableData "E3 Salary Header" = IMD;
        //                 ApplicationArea = Basic, Suite;
        //                 Caption = 'Create Payroll Entries';
        //                 Image = Archive;
        //                 RunObject = Page "E3 Salary List Page";
        //                 RunPageMode = Create;
        //                 ToolTip = 'Executes the Create Payroll Entries action.';
        //             }
        //             action("E3 Created Payroll Entries")
        //             {
        //                 AccessByPermission = TableData "E3 Salary Header" = IMD;
        //                 ApplicationArea = Basic, Suite;
        //                 Image = Archive;
        //                 RunObject = Page "E3 Posted Salary List";
        //                 RunPageMode = Create;
        //                 ToolTip = 'Executes the Created Payroll Entries action.';
        //                 Caption = 'Created Payroll Entries';
        //             }
        //         }
        //     }
        // }
        addbefore(Action39)
        {
            group("E3 Indent Module")
            {
                Caption = 'Indent Module';
                group(CreateIndent)
                {
                    Caption = 'Create Indent';
                    action("E3 Indent Entries")
                    {
                        AccessByPermission = TableData "E3 Indent Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'System Indent Entries';
                        Image = Archive;
                        RunObject = Page "E3 Indent List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Create Indent Entries action.';
                    }
                    action("E3 HIS Indent Entries")
                    {
                        AccessByPermission = TableData "E3 Indent Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'HIS Indent Entries';
                        Image = Archive;
                        RunObject = Page "E3 HIS Indent List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Create Indent Entries action.';
                    }
                }
                group(ApprovedIndent)
                {
                    Caption = 'Approved Indent';
                    // Image = Approved;
                    action(ApprovedIndents)
                    {
                        Caption = 'System Approved Indent List';
                        ApplicationArea = All;
                        Visible = false;
                        RunObject = Page "E3 Approved Indent List";
                        ToolTip = 'Specify a value System Approved Indent List field.';
                    }
                    action(HISApprovedIndents)
                    {
                        Caption = 'Approved Indent List';
                        ApplicationArea = All;
                        RunObject = Page "E3 Approved HIS Indent List";
                        ToolTip = 'Executes the Vendor Quotation action.';
                    }
                    action(ShortClose)
                    {
                        Caption = 'Short Closed List';
                        ApplicationArea = All;
                        RunObject = page "E3 Short Closed Indent List";
                        ToolTip = 'Specify a value Short Closed Indent';
                    }
                }
                group("StoreSalesIndents")
                {
                    Caption = 'Store Indents';
                    action("Released Purchase")
                    {
                        AccessByPermission = TableData "E3 Indent Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Open Store Indents';
                        Image = Archive;
                        //Visible = false;
                        RunObject = Page "E3 HIS Release Indent List";
                        RunPageMode = View;
                        ToolTip = 'Specifies a view Release Indent List';
                    }
                    action("Released Store Indents Stock Issue")
                    {
                        AccessByPermission = TableData "E3 Indent Sale/Purchase Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Released Indents for Stock Issue';
                        Image = Archive;
                        RunObject = Page "HIS Released Sales Indent List";
                        RunPageMode = Create;
                        ToolTip = 'Create a Indents Store List';
                    }
                    action("Stock Issue")
                    {
                        AccessByPermission = TableData "E3 Indent Sale/Purchase Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Stock Issue';
                        Image = Archive;
                        RunObject = Page "E3 Indent Sale/Purchase List";
                        RunPageMode = Create;
                        ToolTip = 'Closed a Closed Indents Store List';
                    }
                    action("ClosedSalesOrderIndentLines")
                    {
                        AccessByPermission = TableData "E3 Indent Line" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Closed Sales Order Indent Lines';
                        Image = Archive;
                        RunObject = Page "E3 Closed SO Indent List";
                        RunPageMode = Create;
                        ToolTip = 'Closed a Closed Indents Sales Order Lines List';
                    }
                }
                group(ReleasedPurchaseIndent)
                {
                    Caption = 'Purchase Indents';
                    action("ReleasedPurchaseIssue")
                    {
                        AccessByPermission = TableData "E3 Indent Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Indents';
                        Image = Archive;
                        RunObject = Page "E3 HIS Issue Indent List";
                        RunPageMode = View;
                        ToolTip = 'Specifies a view Issue Indent List';
                    }
                    action("Released Purchase Indent")
                    {
                        AccessByPermission = TableData "E3 Indent Sale/Purchase Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Indents (In Process)';
                        Image = Archive;
                        RunObject = Page "HIS Released Purch Indent List";
                        RunPageMode = Create;
                        ToolTip = 'Create a Purchase Indents List';
                    }
                    action("Stock Receipt")
                    {
                        AccessByPermission = TableData "E3 Indent Sale/Purchase Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Stock Receipt';
                        //Visible = false;
                        Image = Archive;
                        RunObject = Page "E3 Indent Stock Receipt List";
                        RunPageMode = Create;
                        ToolTip = 'Closed a Purchase Indents List';
                    }
                    action("Closed Purchase Indents")
                    {
                        AccessByPermission = TableData "E3 Indent Sale/Purchase Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Closed Purchase Indents';
                        //Visible = false;
                        Image = Archive;
                        RunObject = Page "E3 Closed Indent List";
                        RunPageMode = Create;
                        ToolTip = 'Closed a Purchase Indents List';
                    }
                }
                group(StockConsumption)
                {
                    Caption = 'Stock Consumption';
                    action("Stock Consumption")
                    {
                        AccessByPermission = TableData "E3 Stock Consumption Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Stock Consumption Creation';
                        Image = Archive;
                        RunObject = Page "E3 Stock Consumption List";
                        RunPageMode = Create;
                        ToolTip = 'Create a new Stock Consumption.';
                    }
                    action("Posted Stock Consumption")
                    {
                        AccessByPermission = TableData "E3 Stock Consumption Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Posted Stock Consumption';
                        Image = Archive;
                        RunObject = Page "E3 Posted Stock Cons. List";
                        RunPageMode = View;
                        ToolTip = 'Specifies a view Stock Consumption.';
                    }
                }

                group("E3 Pharmacy Sales Entries")
                {
                    Caption = 'Pharmacy Sales Entries';
                    action("E3 Pharmacy Sales Invoice")
                    {
                        AccessByPermission = TableData "E3 Pharmacy Sale Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Pharmacy Sales Entries';
                        Image = Archive;
                        RunObject = Page "E3 Pharmacy Sales List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Create Pharmacy Sales Entries action.';
                    }
                    action("E3 Created Pharmacy Sales Entries")
                    {
                        AccessByPermission = TableData "E3 Pharmacy Sale Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Image = Archive;
                        RunObject = Page "E3 Posted Pharmacy Sales List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Created Pharmacy Sales action.';
                        Caption = 'Created Pharmacy Sales Entries';
                    }
                }
                group("E3 Transfer Entries")
                {
                    Caption = 'Transfer Entries';
                    action("E3 Transfer Entries List")
                    {
                        AccessByPermission = TableData "E3 Transfer Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Create Transfer Entries';
                        Image = Archive;
                        RunObject = Page "E3 Transfer List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Create Transfer Entries action.';
                    }
                    action("E3 Created Transfer Entries")
                    {
                        AccessByPermission = TableData "E3 Transfer Header" = IMD;
                        ApplicationArea = Basic, Suite;
                        Image = Archive;
                        RunObject = Page "E3 Posted Transfer List";
                        RunPageMode = Create;
                        ToolTip = 'Executes the Created Transfer action.';
                        Caption = 'Created Transfer Entries';
                    }
                }
                // group(Quotation)
                // {
                //     Caption = 'Purchase Indent';
                //     Image = Quote;
                //     action(VendorQuotation)
                //     {
                //         Caption = 'Purchase Indent Creation';
                //         ApplicationArea = All;
                //         RunObject = Page "E3 Quotation List";
                //         ToolTip = 'Executes the Vendor Quotation action.';
                //     }
                //     action(PurchaseReleased)
                //     {
                //         Caption = 'Purchase Released';
                //         ApplicationArea = All;
                //         RunObject = Page "E3 Indent Purchase Processing";
                //         ToolTip = 'Executes the Released Quotation List action.';
                //     }
                // }
                // action("E3 Indenter Master")
                // {
                //     AccessByPermission = TableData "E3 Indenter Master" = IMD;
                //     ApplicationArea = Basic, Suite;
                //     Caption = 'Indenter Master';
                //     Image = Archive;
                //     RunObject = Page "E3 Indenter Master List";
                //     RunPageMode = Create;
                //     ToolTip = 'Executes the Create Indenter Entries action.';
                // }
                action("E3 GRN Work Sheet")
                {
                    AccessByPermission = TableData "E3 GRN Work Sheet Header" = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted GRN Work Sheet';
                    Image = Archive;
                    RunObject = Page "E3 GRN Work Sheet List";
                    RunPageMode = Create;
                    ToolTip = 'Executes the Posted GRN Work Sheet Entries';
                }
                group(RCDetails)
                {
                    Caption = 'Purchase Agreement';
                    // Image = Ratecontract;
                    group(PurchaseAgreement)
                    {
                        Caption = 'Purchase Agreement Creation';
                        action("E3 RC Details")
                        {
                            AccessByPermission = TableData "E3 Rate Contract Header" = RIMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Purchase Price Agreement';
                            Image = List;
                            RunObject = Page "E3 Rate Contract List";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Create Rate Contract Entries action.';
                        }
                        action("E3 RC Discount Details")
                        {
                            AccessByPermission = TableData "E3 RC Discount Header" = RIMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Purchase Discount Agreement';
                            Image = List;
                            RunObject = Page "E3 RC Discount List";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Create RC Discount Entries action.';
                        }
                    }
                    group(ApprovedList)
                    {
                        Caption = 'Approved Price List';
                        action("E3 Approved RC Details")
                        {
                            AccessByPermission = TableData "E3 Rate Contract Header" = RIMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Approved Purch. Price Aggreement';
                            Image = List;
                            RunObject = Page "E3 App. Rate Contract List";
                            RunPageMode = Create;
                            ToolTip = 'Executes the Approved Rate Contract Entries action.';
                        }
                        action("E3 Approved RC Dis. Details")
                        {
                            AccessByPermission = TableData "E3 RC Discount Header" = RIMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'Approved Disc. Price Aggreement';
                            Image = List;
                            RunObject = Page "E3 App. RC Discount List";
                            RunPageMode = View;
                            ToolTip = 'Executes the App. RC Discount List.';
                        }
                    }
                    group(RCLineList)
                    {
                        action("E3 Approved RC Price Details")
                        {
                            AccessByPermission = TableData "E3 Rate Contract Line" = RIMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'All Price Aggreement List';
                            Image = List;
                            RunObject = Page "E3 Rate Contract Line Lists";
                            RunPageMode = View;
                            ToolTip = 'Executes the RC All List.';
                        }
                        action("E3 Approved RC Disc Details")
                        {
                            AccessByPermission = TableData "E3 RC Discount Line" = RIMD;
                            ApplicationArea = Basic, Suite;
                            Caption = 'All Disc Aggreement List';
                            Image = List;
                            RunObject = Page "All App. RC Discount Line";
                            RunPageMode = View;
                            ToolTip = 'Executes the RC All List.';
                        }
                    }
                }
                // group(StockTransferSetup)
                // {
                //     Caption = 'Stock Transfer Setups';
                //     action("Stock Transfer")
                //     {
                //         AccessByPermission = TableData "E3 Stock Transfer Setup" = RIMD;
                //         ApplicationArea = Basic, Suite;
                //         Caption = 'Stock Transfer Setups';
                //         Image = List;
                //         RunObject = Page "E3 Stock Transfer List";
                //         RunPageMode = View;
                //         ToolTip = 'Executes the Stock Transfer Setup.';
                //     }
                // }
                group(Scheme)
                {
                    Caption = 'Scheme Type';
                    action("E3 Scheme Type")
                    {
                        AccessByPermission = TableData "E3 Scheme Type" = RIMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Scheme Type';
                        Image = List;
                        RunObject = Page "E3 Scheme Type";
                        RunPageMode = View;
                        ToolTip = 'Executes the Scheme Type List.';

                    }
                }
                group(AllIndentLineList)
                {
                    Caption = 'All Indent Line List';
                    action("E3 All Indent Line List")
                    {
                        AccessByPermission = TableData "E3 Indent Line" = RIMD;
                        ApplicationArea = Basic, Suite;
                        Caption = 'All Indent Line List';
                        Image = List;
                        RunObject = Page "E3 All Indent List";
                        RunPageMode = View;
                        ToolTip = 'Executes the All Indent Line List.';
                    }
                }
            }
        }
    }
}


