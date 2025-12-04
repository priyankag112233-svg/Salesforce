@isTest
public class OpportunityTriggerHandlerTest 
{
    static testMethod void opportunityTestMethod()
    {
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        pd.VendorPrice__c = '100';
        pd.SpecialProductVendor__c = '100';
        pd.StartDate__c = system.today();
        
        Product2 pd1 = new Product2();
        pd1.Name = '1:2 C7 Port Splitter';
        pd1.ProductCode = '15651';
        pd1.Family = 'Copper Products';
        pd1.VendorPrice__c = '100';
        pd1.SpecialProductVendor__c = '100';
        pd1.StartDate__c = system.today();
        List<Product2> productList = new List<Product2>{pd,pd1};
        insert productList;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        Pricebook2 pricebook = new Pricebook2(
            Name ='Latest 3c3 Price Book',
            IsActive = true
        );
        insert pricebook;
                        
        PricebookEntry ppe1 = new PricebookEntry();
        ppe1.Product2Id =pd.Id;
        ppe1.UnitPrice = 1400;
        ppe1.Pricebook2Id = pricebookId;
        ppe1.IsActive = true;
        ppe1.MSPMargin__c = 10;
        
        PricebookEntry ppe2 = new PricebookEntry();
        ppe2.Product2Id =pd1.Id;
        ppe2.UnitPrice = 1400;
        ppe2.Pricebook2Id = pricebookId;
        ppe2.IsActive = true;
        ppe2.MSPMargin__c = 10;        
        
        List<PricebookEntry> standardPriceBookEntryList = new List<PricebookEntry>{ppe1,ppe2};
        insert standardPriceBookEntryList;
        
        PricebookEntry ppe3 = new PricebookEntry();
        ppe3.Product2Id =pd.Id;
        ppe3.UnitPrice = 1400;
        ppe3.Pricebook2Id = pricebook.Id;
        ppe3.IsActive = true;
        ppe3.MSPMargin__c = 10;
        
        PricebookEntry ppe4 = new PricebookEntry();
        ppe4.Product2Id =pd1.Id;
        ppe4.UnitPrice = 1400;
        ppe4.Pricebook2Id = pricebook.Id;
        ppe4.IsActive = true;
        ppe4.MSPMargin__c = 10;
        
        List<PricebookEntry> priceBookEntryList = new List<PricebookEntry>{ppe3,ppe4};
        insert priceBookEntryList;
        
        pd.IsActive = true;
        pd1.IsActive = true;
        List<Product2> updateProductList = new List<Product2>{pd,pd1};
        update updateProductList;
        
		Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.BillingCity = 'Banglore';
        Acc.BillingCountry = 'India';
        Acc.Website = 'www.test.com';
        Acc.Status__c = 'Approved';
        insert Acc;
        
        Id BuilderAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        Account Acc1 = new Account();
        Acc1.Name='Test Builder Account';
        Acc1.RecordTypeId = BuilderAccountRecordTypeId;
        Acc1.BillingCity = 'Banglore';
        Acc1.BillingCountry = 'India';
        Acc1.Website = 'www.test1.com';
        Acc.Status__c = 'Approved';
        insert Acc1;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        insert cont;
        
        Contact cont1 = New Contact();
        cont1.Lastname = 'test Builder';
        cont1.AccountId = Acc1.id;
        insert cont1;
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = Acc.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        o.Tender_Id__c = '12345';
        o.Pricebook2Id = pricebookId;
        insert o;
        
        OpportunityLineItem objoppitem = New OpportunityLineItem();
        objoppitem.OpportunityId = o.Id;
        objoppitem.Product2Id = pd.Id;
        objoppitem.UnitPrice = 100;
        objoppitem.Quantity = 10;
        
        OpportunityLineItem objoppitem1 = New OpportunityLineItem();
        objoppitem1.OpportunityId = o.Id;
        objoppitem1.Product2Id = pd.Id;
        objoppitem1.UnitPrice = 100;
        objoppitem1.Quantity = 10;
        List<OpportunityLineItem> lstOppProducts = new List<OpportunityLineItem>{objoppitem,objoppitem1};
        insert lstOppProducts;
        
        Acc1.Status__c = 'Approved';
        update Acc1;
        
        Partner__c objPartner1 = New Partner__c();
        objPartner1.Opportunity__c = o.Id;
        objPartner1.PartnerName__c = Acc1.Id;
        //objPartner1.PrimaryPartner__c = true;
        insert objPartner1;
        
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
        Insert Qt;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = Qt.Id;
        qli.UnitPrice = 65454555.23;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe1.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli; 
        
        
        ContentVersion cv = new ContentVersion(VersionData = EncodingUtil.base64Decode('Test'),Title = 'Test',PathOnClient = 'Test',FileType__c='PO');
        insert cv;
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id].ContentDocumentId;
        cdl.LinkedEntityId = o.Id;
        cdl.ShareType = 'V';
        insert cdl;
                
        o.Document_Type__c = 'MAF';
        //Update o;
        
        system.debug('---'+[Select NumberofProducts__c from opportunity where id=:o.Id]);
        
        o.SyncedQuoteId = Qt.Id;  
        o.PONumber__c = 'Testing121';
        o.stagename = 'Closed Won';
        o.PORecievedDate__c = system.today();
        o.QuoteNoinPO__c = true;
        o.QuotevsPOValidation__c = true;
        o.QuotePartcodeQtyvsPOPartcodeQty__c = true;
        o.BillingAdress__c = true;
        o.ShippingAddress__c = true;
        Update o;
    }
    static testMethod void rcOppTestMethod()
    {
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account customerAccount = new Account();
        customerAccount.Name='Test Account';
        customerAccount.RecordTypeId = customerAccountRecordTypeId;
        customerAccount.BillingStreet = 'Test';
        customerAccount.BillingState = 'Karnataka';
        customerAccount.BillingCountry = 'India';
        customerAccount.RateContractStatus__c = 'Approved';
        customerAccount.RateContractStartDate__c = system.today();
        customerAccount.RateContractEndDate__c = System.today()+1;
        customerAccount.Website='www.test.com';
        
        Id distributorAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Distributor').getRecordTypeId();
        Account distributorAccount = new Account();
        distributorAccount.Name='Test Distributor Account';
        distributorAccount.RecordTypeId = distributorAccountRecordTypeId;
        distributorAccount.BillingCity = 'Banglore';
        distributorAccount.BillingCountry = 'India';
        distributorAccount.Website = 'www.test2.com';
        
        list<Account> accountList = new list<Account>{customerAccount,distributorAccount};
        insert accountList;
        
        customerAccount.Status__c = 'Approved';
        update customerAccount;
        distributorAccount.Status__c = 'Approved';
        update distributorAccount;
        
        Contact cont1 = New Contact();
        cont1.Lastname = 'Test Customer';
        cont1.AccountId = customerAccount.id;
        
        Contact cont2 = New Contact();
        cont2.Lastname = 'Test Distributor';
        cont2.AccountId = distributorAccount.id;
        
        list<Contact> contactList = new list<Contact>{cont1,cont2};
        insert contactList;
        
        Partner__c objPartner1 = New Partner__c();
        //objPartner1.Account__c = customerAccount.Id;
        //objPartner1.Distributor__c = distributorAccount.Id;
        //objPartner1.PrimaryPartner__c = true;
        objPartner1.RCApprovalStatus__c = 'Approved';
        insert objPartner1;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opp';
        opp.AccountId = customerAccount.Id;
        opp.Distributor_Accounts__c = distributorAccount.Id;
        opp.Opportunity_Type__c = 'Rate Contract';
        opp.CloseDate = System.today() + 30;
        opp.StageName = 'Customer';
        opp.Opportunity_approx_value__c = 2000;
        opp.Amount = 0;
        opp.Tender_Id__c = '12345';
        insert opp;
    }
}