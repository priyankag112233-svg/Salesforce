@IsTest
public class LeadConvertActionTest {
    @IsTest
    static void testConvertLead_Success() 
    {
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
        customerAccount.IsPartner__c = true;
        customerAccount.Status__c ='Approved';
        insert customerAccount;

        Contact con = new Contact(FirstName = 'Test', LastName = 'Contact', AccountId = customerAccount.Id);
        insert con;
        
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company'
        );
        insert testLead;

        // Prepare request
        LeadConvertAction.Request req = new LeadConvertAction.Request();
        req.leadId = testLead.Id;
        req.accountId = customerAccount.Id;
        req.contactId = con.Id;

        // Call method
        Test.startTest();
        LeadConvertAction.convertLead(new List<LeadConvertAction.Request>{ req });
        Test.stopTest();

        // Verify lead was converted
        lead l = [SELECT IsConverted, ConvertedAccountId, ConvertedContactId FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals(true, l.IsConverted, 'Lead should be converted.');
        System.assertNotEquals(null, l.ConvertedAccountId, 'Lead should have a converted account.');
        System.assertNotEquals(null, l.ConvertedContactId, 'Lead should have a converted contact.');
    }
}