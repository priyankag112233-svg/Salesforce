@isTest
public class OpportunityProductTriggerHandlerTest 
{
    static testMethod void QuoteApexTestMethod()
    {
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
         
        //Execute an update DML on the Pricebook2 record, to make IsStandard to true
        Update standardPricebook;
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = standardPricebook.id;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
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
        customerAccount.Website='www.test121.com';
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
        
        Opportunity o = new Opportunity();
        o.Name = 'test opp';
        o.AccountId = customerAccount.Id;
        o.CloseDate = System.today() + 30;
        o.StageName = 'Customer';
        o.Opportunity_approx_value__c = 2000;
        o.Amount = 0;
        o.Pricebook2Id = pricebookId;
        o.Opportunity_Type__c='Rate Contract';
        insert o;
        
        Partner__c objPartner1 = New Partner__c();
        objPartner1.Account__c = customerAccount.Id;
        objPartner1.PartnerName__c = Acc.Id;
        objPartner1.RCApprovalStatus__c = 'Approved';
        insert objPartner1;
        
        Partner__c objPartner = New Partner__c();
        objPartner.Opportunity__c = o.Id;
        objPartner.PartnerName__c = Acc.Id;
        insert objPartner;
        
        RateContract__c objRateContract = New RateContract__c();
        objRateContract.Account__c = customerAccount.Id;
        objRateContract.Product__c = pd.Id;
        objRateContract.CustomerTransferPrice__c = 100;
        objRateContract.BuyingPrice__c = 90;
        objRateContract.Quantity__c = 1000;
        insert objRateContract;
        
        RateContract__c objRateContract1 = New RateContract__c();
        objRateContract1.PartnerDistributor__c = objPartner1.Id;
        objRateContract1.Account__c = objPartner1.PartnerName__c;
        objRateContract1.Product__c = pd.Id;
        objRateContract1.CustomerTransferPrice__c = 100;
        objRateContract1.BuyingPrice__c = 90;
        objRateContract1.Quantity__c = 1000;
        insert objRateContract1;
            
        OpportunityLineItem objoppitem= New OpportunityLineItem();
        objoppitem.OpportunityId = o.Id;
        objoppitem.Product2Id = pd.Id;
        objoppitem.UnitPrice = 100;
        objoppitem.Quantity =10;
        //insert objoppitem;
        
        OpportunityLineItem objoppitem1 = New OpportunityLineItem();
        objoppitem1.OpportunityId = o.Id;
        objoppitem1.Product2Id = pd.Id;
        objoppitem1.UnitPrice = 100;
        objoppitem1.Quantity =10;
        List<OpportunityLineItem> oppitemList = New List<OpportunityLineItem>{objoppitem,objoppitem1};
        insert oppitemList;
        
        delete objoppitem1;
    }
}