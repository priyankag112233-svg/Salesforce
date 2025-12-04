@isTest
public class AccountTriggerHandlerTest 
{
	static testMethod void checkOwnerChange()
    {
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
        
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account customerAccount = new Account();
        customerAccount.Name='Test Customer Account';
        customerAccount.RecordTypeId = customerAccountRecordTypeId;
        customerAccount.BillingStreet = 'Test';
        customerAccount.BillingState = 'Karnataka';
        customerAccount.BillingCountry = 'India';
        customerAccount.RateContractStatus__c = 'Approved';
        customerAccount.RateContractStartDate__c = system.today();
        customerAccount.RateContractEndDate__c = System.today()+1;
        customerAccount.Website='www.customer.com';
        insert customerAccount;
        
        Contact cont = New Contact();
        cont.Lastname = 'test Builder';
        cont.AccountId = customerAccount.id;
        insert cont;
        
        customerAccount.OwnerId = objUser.Id;
        update customerAccount;
    }
}