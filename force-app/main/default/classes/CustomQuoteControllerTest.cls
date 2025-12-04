@isTest
public class CustomQuoteControllerTest {
    
    static testMethod void SIPartner(){
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Approved';
        Qt.MarginApprovalStatus__c = 'Not Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        qtList.add(Qt);
        Insert qtList;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.UnitPrice = 65454555.23;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli; 
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(qtList[0].Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(qtList[0]);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        ext.convert(0);
        Test.StopTest();
    }
    
    static testMethod void testmethod1(){
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Approved';
        Qt.MarginApprovalStatus__c = 'Not Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        qtList.add(Qt);
        Insert qtList;
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.UnitPrice = 1;
        qli.Product2Id = pd.id;
        qli.Discount = 0;
        qli.Quantity = 1;
        qli.PricebookEntryId = ppe.Id;
        insert qli; 
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(qtList[0].Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(qtList[0]);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        Test.StopTest();
    }
    
    
    static testMethod void showformfalse(){
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        Id CustomerQuoteRecordTypeId = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('End_Customer').getRecordTypeId();

        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.RecordTypeId = CustomerQuoteRecordTypeId;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Approved';
        Qt.MarginApprovalStatus__c = 'Not Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        Insert Qt;
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = Qt.Id;
        qli.UnitPrice = 1400;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli; 
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(Qt.Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(Qt);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        Test.StopTest();
    }
    
    static testMethod void showformfalse1(){
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Approved';
        Qt.MarginApprovalStatus__c = 'Not Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        Insert Qt;
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = Qt.Id;
        qli.UnitPrice = 65454555.23;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli; 
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(Qt.Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(Qt);     
        CustomQuoteController ext = new CustomQuoteController(sc);
        Test.StopTest();
    }
    
    static testMethod void QuoteLinetsNull(){
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        Qt.Grand_Total_Approval__c=true;
        Qt.ApprovalStatus__c='Approved';
        Qt.ShippingHandling=1100000;
        Qt.MarginApprovalStatus__c ='Submitted';
        Insert Qt; 
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(Qt.Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(Qt);     
        CustomQuoteController ext = new CustomQuoteController(sc); 
        ext.print();
        ext.Country='India';
        ext.TotalAmount='1300000';
        ext.TotalValue='50000';
        ext.TaxAmt=18.00;
        update qt;
        Test.StopTest();
    }
    
    static testMethod void discountnotsubmitted(){
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Not Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        qtList.add(Qt);
        Insert qtList;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.UnitPrice = 65454555.23;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli;       
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(qtList[0].Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(qtList[0]);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        Test.StopTest();
    }
    
    static testMethod void discountsubmitted(){
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        Qt.MarginApprovalStatus__c = 'Submitted';
        qtList.add(Qt);
        Insert qtList;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.UnitPrice = 1400;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli;       
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(qtList[0].Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(qtList[0]);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        Test.StopTest();
    }
    
    
    static testMethod void discountapproved(){
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        ppe.CurrencyIsoCode = 'USD';
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        o.CurrencyIsoCode = 'USD';
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        qt.Grand_Total_Approval__c=true;
        qt.ShippingHandling=1000000;
        qt.ShippingHandling=1000000;
        qtList.add(Qt);
        Insert qtList;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.UnitPrice = 65454555.23;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli; 
        
        Qt.ApprovalStatus__c = 'Approved';
        qt.MarginApprovalStatus__c='Approved';
        update Qt;
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(qtList[0].Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(qtList[0]);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        Test.StopTest();
    }
    
    static testMethod void Totalvaluezero(){
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        ppe.CurrencyIsoCode = 'AED';
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        o.CurrencyIsoCode = 'AED';
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Approved';
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        Insert Qt;
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = Qt.Id;
        qli.UnitPrice = 1;
        qli.Product2Id = pd.id;
        qli.Discount = 1;
        qli.Quantity = 1;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        insert qli; 
        
        Test.StartTest(); 
        PageReference testPage = Page.CustomQuote; 
        Test.setCurrentPage(testPage);
        testPage.getParameters().put('Id', String.valueOf(Qt.Id));
        ApexPages.StandardController sc = new  ApexPages.StandardController(Qt);     
        CustomQuoteController ext = new CustomQuoteController(sc);    
        ext.getShowPrintLink();
        ext.print();
        ext.cancel();
        Test.StopTest();
    }

}