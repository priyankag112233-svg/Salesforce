@isTest
public class RateContractQuoteControllerTest 
{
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
        
        RateContract__c objRateContract = New RateContract__c();
        objRateContract.Account__c = Acc.Id;
        objRateContract.Product__c = pd.Id;
        objRateContract.CustomerTransferPrice__c = 100;
        objRateContract.BuyingPrice__c = 90;
        objRateContract.Quantity__c = 1000;
        insert objRateContract;
        
        Test.StartTest(); 
            PageReference testPage = Page.RateContractQuote; 
            Test.setCurrentPage(testPage);
            testPage.getParameters().put('recordId', String.valueOf(Acc.Id));
            testPage.getParameters().put('AddonProduct', 'False');
            ApexPages.StandardController sc = new  ApexPages.StandardController(Acc);     
            RateContractQuoteController ext = new RateContractQuoteController();    
            ext.print();
            ext.cancel();
        Test.StopTest();
    }
    static testMethod void SIPartner1(){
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
        
        Id PartnerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        Account partnerAcc = new Account();
        partnerAcc.Name='Test Partner Account';
        partnerAcc.RecordTypeId = PartnerAccountRecordTypeId;
        partnerAcc.BillingStreet = 'Test';
        partnerAcc.BillingState = 'Karnataka';
        partnerAcc.BillingCountry = 'India';
        partnerAcc.Website='www.testpartner.com';
        insert partnerAcc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        
        Contact cont1 = New Contact();
        cont1.Lastname = 'Test Consultant Contact';
        cont1.AccountId = partnerAcc.id;
        
        list<Contact> contactList = new list<Contact>{cont,cont1};
        insert contactList;
        
        Partner__c objPartner = New Partner__c();
        objPartner.Account__c = acc.Id;
        objPartner.PartnerName__c = partnerAcc.Id;
        objPartner.RCApprovalStatus__c = 'Approved';
        insert objPartner;
        
        RateContract__c objRateContract = New RateContract__c();
        objRateContract.PartnerDistributor__c = objPartner.Id;
        objRateContract.Account__c = Acc.Id;
        objRateContract.Product__c = pd.Id;
        objRateContract.CustomerTransferPrice__c = 100;
        objRateContract.BuyingPrice__c = 90;
        objRateContract.Quantity__c = 1000;
        insert objRateContract;
        
        Test.StartTest(); 
            PageReference testPage = Page.RateContractQuote; 
            Test.setCurrentPage(testPage);
            testPage.getParameters().put('recordId', String.valueOf(objPartner.Id));
            testPage.getParameters().put('AddonProduct', 'False');
            ApexPages.StandardController sc = new  ApexPages.StandardController(Acc);     
            RateContractQuoteController ext = new RateContractQuoteController();    
            ext.print();
            ext.cancel();
        Test.StopTest();
    }
}