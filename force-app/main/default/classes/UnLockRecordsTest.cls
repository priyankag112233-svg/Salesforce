@isTest
public class UnLockRecordsTest {
    
    @testSetup
    static void setupData() {
        Profile objProfile = [SELECT Id,Name 
                              FROM Profile 
                              WHERE Name='Sales User'];
        User objUser = new User(
            Username = 'testuser' + DateTime.now().getTime() + '@test.com',  // Ensure unique username
            Alias = 'tuser',
            Email = 'testuser@test.com',
            ProfileId = objProfile.Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            FirstName = 'Test',
            LastName = 'User',
            CompanyName = 'Test Company'
        );
        
        Insert objUser;
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        pd.VendorPrice__c = '100';
        pd.SpecialProductVendor__c = '100';
        pd.StartDate__c = system.today();
        insert pd;
        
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
        insert ppe1;
        
        PricebookEntry ppe2 = new PricebookEntry();
        ppe2.Product2Id =pd.Id;
        ppe2.UnitPrice = 1400;
        ppe2.Pricebook2Id = pricebook.Id;
        ppe2.IsActive = true;
        ppe2.MSPMargin__c = 10;
        insert ppe2;
        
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
        
        Id distributorAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Distributor').getRecordTypeId();
        Account distributorAccount = new Account();
        distributorAccount.Name='Test Distributor Account';
        distributorAccount.RecordTypeId = distributorAccountRecordTypeId;
        distributorAccount.BillingCity = 'Banglore';
        distributorAccount.BillingCountry = 'India';
        distributorAccount.Website = 'www.test2.com';
        
        Id builderAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Builder').getRecordTypeId();
        Account builderAccount = new Account();
        builderAccount.Name='Test Builder Account';
        builderAccount.RecordTypeId = builderAccountRecordTypeId;
        builderAccount.BillingCity = 'Banglore';
        builderAccount.BillingCountry = 'India';
        builderAccount.Website = 'www.test2.com';
        
        Id consultantAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Architect_Builder_Consultant').getRecordTypeId();
        Account consultantAccount = new Account();
        consultantAccount.Name='Test Consultant Account';
        consultantAccount.RecordTypeId = consultantAccountRecordTypeId;
        consultantAccount.BillingCity = 'Banglore';
        consultantAccount.BillingCountry = 'India';
        consultantAccount.Website = 'www.test2.com';
        
        list<Account> accountList = new list<Account>{customerAccount,partnerAccount,distributorAccount,builderAccount,consultantAccount};
        insert accountList;
        
        Contact cont = New Contact();
        cont.Lastname = 'test';
        cont.AccountId = customerAccount.id;
        
        Contact cont1 = New Contact();
        cont1.Lastname = 'Test Partner Contact';
        cont1.AccountId = partnerAccount.id;
        
        Contact cont2 = New Contact();
        cont2.Lastname = 'Test Distributor Contact';
        cont2.AccountId = distributorAccount.id;
        
        Contact cont3 = New Contact();
        cont3.Lastname = 'Test Builder Contact';
        cont3.AccountId = builderAccount.id;
        
        Contact cont4 = New Contact();
        cont4.Lastname = 'Test Consultant Contact';
        cont4.AccountId = consultantAccount.id;
        
        list<Contact> contactList = new list<Contact>{cont,cont1,cont2,cont3,cont4};
        insert contactList;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'test opp';
        opp.AccountId = customerAccount.Id;
        opp.BuilderAccount__c = builderAccount.Id;
        opp.Distributor_Accounts__c = distributorAccount.Id;
        opp.Architect_Builder_Consultant_Account__c = consultantAccount.Id;
        opp.Partner_End_Customer_Account__c = partnerAccount.Id;
        opp.DistributorPartnerAccount__c = partnerAccount.Id;
        opp.CloseDate = System.today() + 30;
        opp.StageName = 'Qualification';
        opp.Opportunity_approx_value__c = 2000;
        opp.Amount = 0;
        opp.Tender_Id__c = '12345';
        opp.Pricebook2Id = pricebook.Id;
        
        Opportunity opp1 = new Opportunity();
        opp1.Name = 'test opp';
        opp1.AccountId = customerAccount.Id;
        opp1.BuilderAccount__c = builderAccount.Id;
        opp1.Distributor_Accounts__c = distributorAccount.Id;
        opp1.Architect_Builder_Consultant_Account__c = consultantAccount.Id;
        opp1.Partner_End_Customer_Account__c = partnerAccount.Id;
        opp1.DistributorPartnerAccount__c = partnerAccount.Id;
        opp1.CloseDate = System.today() + 30;
        opp1.StageName = 'Qualification';
        opp1.Opportunity_approx_value__c = 2000;
        opp1.Amount = 0;
        opp1.Tender_Id__c = '123hfjfj45';
        opp1.Pricebook2Id = pricebook.Id;
        
        List<Opportunity> lstOpps = new List<Opportunity>{opp,opp1};
        insert lstOpps;
        
        OpportunityLineItem objoppitem1 = New OpportunityLineItem();
        objoppitem1.OpportunityId = opp.Id;
        objoppitem1.Product2Id = pd.Id;
        objoppitem1.UnitPrice = 100;
        objoppitem1.Quantity = 10;
        objoppitem1.PricebookEntryId = ppe2.id;
        List<OpportunityLineItem> lstOppProducts = new List<OpportunityLineItem>{objoppitem1};
        insert lstOppProducts;
        
        Partner__c objPartner1 = New Partner__c();
        objPartner1.Opportunity__c = opp.Id;
        objPartner1.PartnerName__c = partnerAccount.Id;
        objPartner1.PrimaryPartner__c = true;
        insert objPartner1;
        
    }
	static testMethod void testUnLockRecords(){
        
        User objUser = [SELECT Id FROM User WHERE Email='testuser@test.com'];
        List<Opportunity> oppList = [SELECT Id,Document_Type__c FROM Opportunity LIMIT 2];
        
        oppList[0].Document_Type__c = 'MAF';
        //update oppList[0];
        
        OpportunityShare oppshare = new OpportunityShare();
        oppshare.OpportunityId = oppList[0].Id;
        oppshare.UserOrGroupId = objUser.Id;
		oppshare.OpportunityAccessLevel = 'Edit';    
        
        OpportunityShare oppshare1 = new OpportunityShare();
        oppshare1.OpportunityId = oppList[1].Id;
        oppshare1.UserOrGroupId = objUser.Id;
		oppshare1.OpportunityAccessLevel = 'Edit';
        
        List<OpportunityShare> lstOppShares = new List<OpportunityShare>{oppshare,oppshare1};
        insert lstOppShares;
        
        List<Opportunity> lockOpportunityList = new List<Opportunity>();
        Approval.LockResult[] lrList1 = Approval.lock(new List<Opportunity>{oppList[0]}, false);
        list<String> lst1 = CheckPendingApproval.lockRecord(new List<Id>{oppList[1].Id});
        system.runAs(objUser){
            UnLockRecords.unLockRecord(new List<Id>{oppList[0].Id});
        }
        UnLockRecords.unLockRecord(new List<Id>{oppList[0].Id});
        list<String> lst = LockRecords.lockRecord(new List<Id>{oppList[1].Id});
        list<Opportunity> opportunitylst = LockRecords.GetLockedOpportunities();
        OpportunityTriggerHandler.checkDocumentType(new List<Opportunity>{oppList[0]});
    }
    static testMethod void testUnLockRecords1(){
        
        User objUser = [SELECT Id FROM User WHERE Email='testuser@test.com'];
		List<Account> acclist = [SELECT Id FROM Account WHERE Recordtype.Name='Customer' LIMIT 2];
        List<Opportunity> oppList = [SELECT Id,Document_Type__c FROM Opportunity LIMIT 2];
        
        oppList[0].Document_Type__c = 'MAF';
        //update oppList[0];
        
        AccountShare accshare = new AccountShare();
        accshare.AccountId = acclist[0].Id;
        accshare.UserOrGroupId = objUser.Id;
		accshare.AccountAccessLevel = 'Edit';
        accshare.OpportunityAccessLevel = 'Edit';
        
        List<AccountShare> lstOppShares = new List<AccountShare>{accshare};
        insert lstOppShares;
        
        List<Account> lockOpportunityList = new List<Account>();
        Approval.LockResult[] lrList1 = Approval.lock(new List<Account>{acclist[0]}, false);
        
        system.runAs(objUser){
            UnLockRecords.unLockRecord(new List<Id>{acclist[0].Id});
        }
        UnLockRecords.unLockRecord(new List<Id>{acclist[0].Id});
        list<String> lst = LockRecords.lockRecord(new List<Id>{oppList[1].Id});
        list<Opportunity> opportunitylst = LockRecords.GetLockedOpportunities();
        list<Account> accountlst = LockRecords.GetLockedAccounts();
        OpportunityTriggerHandler.checkDocumentType(new List<Opportunity>{oppList[1]});
    }
}