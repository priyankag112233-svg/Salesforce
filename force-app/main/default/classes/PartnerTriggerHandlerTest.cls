@isTest
public class PartnerTriggerHandlerTest 
{
    static testMethod void checkOppProducts()
    {
		Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.BillingCity = 'Banglore';
        Acc.BillingCountry = 'India';
        Acc.RateContractStatus__c = 'Approved';
        Acc.Website = 'www.test.com';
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
        o.Opportunity_Type__c='Rate Contract';
        insert o;        
        
        Partner__c objPartner1 = New Partner__c();
        objPartner1.Account__c = Acc.Id;
        objPartner1.PartnerName__c = Acc.Id;
        insert objPartner1;
        
        Partner__c objPartner = New Partner__c();
        objPartner.Opportunity__c = o.Id;
        objPartner.PartnerName__c = Acc.Id;
        insert objPartner;
    }
}