@isTest
public class UpdateCustomerAPITest {
	static testMethod void updateCustomerAPITestMethod() 
    {
        System.runas(new User(Id = Userinfo.getUserId())){
            
            Id partnerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
            
            Account partnerAccount = new Account();
            partnerAccount.Name='Test Partner Account';
            partnerAccount.RecordTypeId = partnerAccountRecordTypeId;
            partnerAccount.BillingStreet = 'Test';
            partnerAccount.BillingState = 'Karnataka';
            partnerAccount.BillingCountry = 'India';
            partnerAccount.RateContractStatus__c = 'Approved';
            partnerAccount.RateContractStartDate__c = system.today();
            partnerAccount.RateContractEndDate__c = System.today()+1;
            partnerAccount.Website='www.partner.com';
            insert partnerAccount;
            
            String json = '';
        	json = '{"Name" :"'+partnerAccount.Name+'","SAPCustomerId" :"12312","Website" :"'+partnerAccount.Website+'"}';  

            Test.startTest();
                RestRequest request = new RestRequest();
                RestResponse responseRest = new RestResponse();
                request.requestURI = '/services/apexrest/UpdateCustomer/';
                request.httpMethod = 'POST';
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                UpdateCustomerAPI.Response data = UpdateCustomerAPI.updateSAPCustomerId();
            Test.stopTest();
        }
    }
}