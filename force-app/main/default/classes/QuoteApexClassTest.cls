@istest
public class QuoteApexClassTest {
    static testMethod void QuoteApexTestMethod(){
        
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
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.BillingStreet = 'Test';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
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
        o.Partner_Account__c = Acc.id;
        o.Partner_SI_Account_2__c = Acc.id;
        o.Partner_SI_Account_3__c = Acc.id;
        insert o;
        
        Partner__c objPartner = New Partner__c();
        objPartner.Opportunity__c = o.id;
        objPartner.PartnerName__c = Acc.id;
        insert objPartner;
        
        Quote Qt = new Quote();
        Id ProPartnerSIRecordTypeId = Schema.SObjectType.Quote.getRecordTypeInfosByDeveloperName().get('SI_Partner').getRecordTypeId();
        Qt.Name = 'System Integrator Quote';
        Qt.RecordTypeId = ProPartnerSIRecordTypeId;
        Qt.OpportunityId = o.Id;
        Qt.Partner_System_integratorss__c = Acc.id;
        Qt.BillingStreet = 'Test';
        Qt.BillingState = 'Karnataka';
        Qt.BillingCountry = 'India';
        Insert Qt;
        
    }
}