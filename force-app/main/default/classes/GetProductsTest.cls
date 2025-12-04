@isTest
public class GetProductsTest {
	static testMethod void SIPartner(){
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account customerAccount = new Account();
        customerAccount.Name='Test Account';
        customerAccount.RecordTypeId = ProAccountRecordTypeId;
        customerAccount.BillingStreet = 'Test';
        customerAccount.BillingState = 'Karnataka';
        customerAccount.BillingCountry = 'India';
        customerAccount.RateContractStatus__c = 'Approved';
        customerAccount.RateContractStartDate__c = system.today();
        customerAccount.RateContractEndDate__c = System.today()+1;
        customerAccount.Website='www.test.com';
        insert customerAccount;
        
        Id PartnerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Partner Account';
        Acc.RecordTypeId = PartnerAccountRecordTypeId;
        Acc.BillingStreet = 'Test';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.Website='www.testpartner.com';
        insert Acc;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = Acc.id;
        
        Contact cont1 = New Contact();
        cont1.Lastname = 'Test Consultant Contact';
        cont1.AccountId = customerAccount.id;
        
        list<Contact> contactList = new list<Contact>{cont,cont1};
        insert contactList;
                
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
        pd1.Family = 'Special Product';
        pd1.VendorPrice__c = '100';
        pd1.SpecialProductVendor__c = '100';
        pd1.StartDate__c = system.today();
        pd1.MOQ__c = 10;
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
        
        Sample__c objSample = new Sample__c();
        objSample.Account__c = customerAccount.Id;
        insert objSample;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'test opp';
        opp.AccountId = customerAccount.Id;
        opp.CloseDate = System.today() + 30;
        opp.StageName = 'Customer';
        opp.Opportunity_approx_value__c = 2000;
        opp.Amount = 0;
        opp.Tender_Id__c = '12345';
        opp.Pricebook2Id = pricebookId;
        insert opp;
        
        OpportunityLineItem objoppitem = New OpportunityLineItem();
        objoppitem.OpportunityId = opp.Id;
        objoppitem.Product2Id = pd1.Id;
        objoppitem.UnitPrice = 100;
        objoppitem.Quantity = 5;
       
        List<OpportunityLineItem> lstOppProducts = new List<OpportunityLineItem>{objoppitem};
        //insert lstOppProducts;
        //
        Partner__c objPartner1 = New Partner__c();
        objPartner1.Account__c = customerAccount.Id;
        objPartner1.PartnerName__c = Acc.Id;
        objPartner1.RCApprovalStatus__c = 'Approved';
        insert objPartner1;
        
        RateContract__c objRateContract = New RateContract__c();
        objRateContract.Account__c = customerAccount.Id;
        objRateContract.Product__c = pd.Id;
        objRateContract.CustomerTransferPrice__c = 100;
        objRateContract.BuyingPrice__c = 90;
        objRateContract.Quantity__c = 1000;
        insert objRateContract;
        
        List<Product2> activeProductList = RateContractController.getActiveProducts(customerAccount.Id,'',25,25);
        List<Product2> activeProductList1 = RateContractController.getActiveProducts(customerAccount.Id,'156',25,25);
        RateContractController.saveRateContracts(customerAccount.Id,new List<Product2>{pd,pd1});
        List<Product2> activeProdList = GetSampleProducts.getActiveProducts(objSample.Id,'',25,25);
        List<Product2> activeProdList1 = GetSampleProducts.getActiveProducts(objSample.Id,'156',25,25);
        GetSampleProducts.saveSamples(objSample.id,new List<Product2>{pd,pd1});
        List<List<Opportunity>> oppList = GetSpecialProducts.getOpportunitiesInLists();
        List<List<RateContract__c>> lst = RateContractController.getRCProducts(new List<Id>{objPartner1.Id});
        List<RateContract__c> activeRCList = RateContractController.getPartnerRCProducts(objPartner1.Id);
        RateContractController.savePartnerRateContracts(objPartner1.Id,activeRCList);
    }
}