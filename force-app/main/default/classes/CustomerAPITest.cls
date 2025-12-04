@isTest
public class CustomerAPITest {
	static testMethod void customerAPITestMethod() 
    {
        System.runas(new User(Id = Userinfo.getUserId())){
            
            Id partnerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Partner').getRecordTypeId();
            Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
            Id distributorAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Distributor').getRecordTypeId();
            Id consultantAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Architect_Builder_Consultant').getRecordTypeId();
            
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
            
            Account distributorAccount = new Account();
            distributorAccount.Name='Test Distributor Account';
            distributorAccount.RecordTypeId = distributorAccountRecordTypeId;
            distributorAccount.BillingStreet = 'Test';
            distributorAccount.BillingState = 'Karnataka';
            distributorAccount.BillingCountry = 'India';
            distributorAccount.RateContractStatus__c = 'Approved';
            distributorAccount.RateContractStartDate__c = system.today();
            distributorAccount.RateContractEndDate__c = System.today()+1;
            distributorAccount.Website='www.distributor.com';
            
            Account consultantAccount = new Account();
            consultantAccount.Name='Test Consultant Account';
            consultantAccount.RecordTypeId = consultantAccountRecordTypeId;
            consultantAccount.BillingStreet = 'Test';
            consultantAccount.BillingState = 'Karnataka';
            consultantAccount.BillingCountry = 'India';
            consultantAccount.RateContractStatus__c = 'Approved';
            consultantAccount.RateContractStartDate__c = system.today();
            consultantAccount.RateContractEndDate__c = System.today()+1;
            consultantAccount.Website='www.consultant.com';
            
            List<Account> accountList = new List<Account>{partnerAccount,customerAccount,distributorAccount,consultantAccount};
            insert accountList;
            
            Contact cont = New Contact();
            cont.Lastname = 'test';
            cont.AccountId = partnerAccount.id;
            
            Contact cont1 = New Contact();
            cont1.Lastname = 'test Builder';
            cont1.AccountId = customerAccount.id;
            
            Contact cont2 = New Contact();
            cont2.Lastname = 'test Consultant';
            cont2.AccountId = consultantAccount.id;
            
            Contact cont3 = New Contact();
            cont3.Lastname = 'test Distributor';
            cont3.AccountId = distributorAccount.id;
            
            List<Contact> contactList = new List<Contact>{cont,cont1,cont2,cont3};
            insert contactList;
            
            Product2 pd = new Product2();
            pd.Name = '1:2 C6 Port Splitter';
            pd.ProductCode = '15650';
            pd.Family = 'Copper Products';
            insert pd;
            
            Pricebook2 standardPricebook = new Pricebook2(
                Id = Test.getStandardPricebookId(),
                IsActive = true
            );
             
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
            
            Opportunity opp = new Opportunity();
            opp.Name = 'test opp';
            opp.AccountId = customerAccount.id;
            opp.Distributor_Accounts__c = distributorAccount.Id;
            opp.Architect_Builder_Consultant_Account__c = consultantAccount.Id;
            opp.CloseDate = System.today() + 30;
            opp.Type = 'Stock';
            opp.StageName = 'Negotiation/Review';
            opp.Opportunity_approx_value__c = 2000;
            opp.Amount = 0;
            opp.Tender_Id__c = '12345';
            opp.Pricebook2Id = pricebookId;
            insert opp;
            
            OpportunityLineItem objoppitem = New OpportunityLineItem();
            objoppitem.OpportunityId = opp.Id;
            objoppitem.Product2Id = pd.Id;
            objoppitem.UnitPrice = 100;
            objoppitem.Quantity = 10;
            insert objoppitem;
            
            String json = '';
        	json = '{"FromDate" :"'+system.now().format('YYYY-MM-dd')+'","ToDate" :"'+system.now().format('YYYY-MM-dd')+'"}';  

            Test.startTest();
                RestRequest request = new RestRequest();
                RestResponse responseRest = new RestResponse();
                request.requestURI = '/services/apexrest/Customers/';
                request.httpMethod = 'POST';
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                request.requestBody = Blob.valueof(json);
                RestContext.request = request;
                RestContext.response = responseRest;
                CustomerAPI.Response data = CustomerAPI.getCustomers();
            Test.stopTest();
        }
    }
}