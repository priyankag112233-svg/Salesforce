@isTest
public class InActiveAccountsReportTest {
	static testMethod void testMethodCheckActiveAccounts(){
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C7 Port Splitter';
        pd.ProductCode = '15651';
        pd.Family = 'Copper Products';
        pd.VendorPrice__c = '100';
        pd.SpecialProductVendor__c = '100';
        pd.StartDate__c = system.today();
        List<Product2> productList = new List<Product2>{pd};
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
        
        List<PricebookEntry> standardPriceBookEntryList = new List<PricebookEntry>{ppe1};
        insert standardPriceBookEntryList;
        
        pd.IsActive = true;
        update pd;
        
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account customerAccount = new Account();
        customerAccount.Name='Test Account';
        customerAccount.RecordTypeId = customerAccountRecordTypeId;
        customerAccount.BillingStreet = 'Test';
        customerAccount.BillingState = 'Karnataka';
        customerAccount.BillingCountry = 'India';
        //Acc.RateContractStatus__c = 'Approved';
        customerAccount.RateContractStartDate__c = system.today();
        customerAccount.RateContractEndDate__c = System.today()+1;
        customerAccount.Website='www.test.com';
        
        Id partnerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        Account partnerAccount = new Account();
        partnerAccount.Name='Test Partner Account';
        partnerAccount.RecordTypeId = partnerAccountRecordTypeId;
        partnerAccount.BillingCity = 'Banglore';
        partnerAccount.BillingCountry = 'India';
        partnerAccount.Website = 'www.test1.com';
        partnerAccount.Status__c = 'Approved';
        
        list<Account> accountList = new list<Account>{customerAccount,partnerAccount};
        insert accountList;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = customerAccount.id;
        
        Contact cont1 = New Contact();
        cont1.Lastname = 'Test Partner Contact';
        cont1.AccountId = partnerAccount.id;
        
        list<Contact> contactList = new list<Contact>{cont,cont1};
        insert contactList;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'test opp';
        opp.AccountId = customerAccount.Id;
        opp.CloseDate = System.today() + 30;
        opp.StageName = 'Customer';
        opp.Opportunity_approx_value__c = 2000;
        opp.Amount = 0;
        opp.Tender_Id__c = '12345ggdgd';
        opp.Pricebook2Id = pricebookId;
        
        Opportunity opp1 = new Opportunity();
        opp1.Name = 'test opp';
        opp1.AccountId = customerAccount.Id;
        opp1.CloseDate = System.today() + 30;
        opp1.StageName = 'Customer';
        opp1.Opportunity_approx_value__c = 2000;
        opp1.Amount = 0;
        opp1.Tender_Id__c = '12345';
        opp1.Pricebook2Id = pricebookId;
        Datetime yesterday = Datetime.now().addDays(-60);
        opp1.CreatedDate = yesterday;
        
        list<Opportunity> opportunityList = new list<Opportunity>{opp,opp1};
        insert opportunityList;
        
        Partner__c objPartner = New Partner__c();
        objPartner.Opportunity__c = opp.Id;
        objPartner.PartnerName__c = partnerAccount.Id;
        insert objPartner;        
        
        OpportunityLineItem objoppitem = New OpportunityLineItem();
        objoppitem.OpportunityId = opp.Id;
        objoppitem.Product2Id = pd.Id;
        objoppitem.UnitPrice = 100;
        objoppitem.Quantity = 10;
        List<OpportunityLineItem> lstOppProducts = new List<OpportunityLineItem>{objoppitem};
        insert lstOppProducts;
        
        

        InActiveAccountsReport.sendReport();
        InActiveOpportunityReport.sendReport();
        List<Messaging.SingleEmailMessage> lst = new List<Messaging.SingleEmailMessage>();
		OpenOppReportController.sendOpenOpportunities();
        Messaging.EmailFileAttachment attach = InActiveOpportunityReport.attachementBuilder('attachmentBody',' Opportunity Inactive - 25 Days Report');
        InActiveOpportunityProductsReport.sendReport();
        InActiveSAPProducts.sendReport();
    }
}