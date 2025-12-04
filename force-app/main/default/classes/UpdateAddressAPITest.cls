@isTest
public class UpdateAddressAPITest {
	static testMethod void updateAddressTestMethod() 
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
            partnerAccount.SAPCustomerId__c = '12312';
            insert partnerAccount;
            
            String json = '';
        	json = '{"AddressType" :"B","SAPCustomerId" :"12312","AddressId" :"Test Partner Address","AddressName2":"Jaya Nagar 4th block","AddressName3":"","StreetPOBox":"","StreetNo":"2","Block":"4th","Building":"","City":"Bangalore","State":"Karnataka","Country":"India","Zipcode":"517257"}';  

            Test.startTest();
                RestRequest request = new RestRequest();
                RestResponse responseRest = new RestResponse();
                request.requestURI = '/services/apexrest/UpdateAddress/';
                request.httpMethod = 'POST';
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                UpdateAddressAPI.Response data = UpdateAddressAPI.updateAddress();
            Test.stopTest();
        }
    }
    static testMethod void updateAddressTestMethod1() 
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
            partnerAccount.SAPCustomerId__c = '12312';
            insert partnerAccount;
            
            Address__c add = new Address__c();
            add.Account__c = partnerAccount.Id;
            add.Name = 'Test Partner Address';
            add.AddressType__c = 'Bill To';
            insert add;
            
            String json = '';
        	json = '{"AddressType" :"B","SAPCustomerId" :"12312","AddressId" :"Test Partner Address","AddressName2":"Jaya Nagar 4th block","AddressName3":"","StreetPOBox":"","StreetNo":"2","Block":"4th","Building":"","City":"Bangalore","State":"Karnataka","Country":"India","Zipcode":"517257"}';  

            Test.startTest();
                RestRequest request = new RestRequest();
                RestResponse responseRest = new RestResponse();
                request.requestURI = '/services/apexrest/UpdateAddress/';
                request.httpMethod = 'POST';
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                UpdateAddressAPI.Response data = UpdateAddressAPI.updateAddress();
            Test.stopTest();
        }
    }
}