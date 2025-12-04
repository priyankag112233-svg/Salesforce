@isTest
public class SyncQuoteControllerTest {
	static testMethod void sendSalesQuoteTestMethod() 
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
        
        Contact cont = New Contact();
        cont.Lastname = 'test Builder';
        cont.AccountId = customerAccount.id;
        insert cont;
        
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '15650';
        pd.Family = 'Copper Products';
        insert pd;
        
        Id pricebookId = Test.getStandardPricebookId();
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = pricebookId;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        pd.IsActive = true;
        update pd;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test opp';
        opp.AccountId = customerAccount.Id;
        opp.CloseDate = System.today() + 30;
        opp.StageName = 'Prosecting';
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

		Partner__c objPartner1 = New Partner__c();
        objPartner1.Opportunity__c = opp.Id;
        objPartner1.PartnerName__c = customerAccount.Id;
        insert objPartner1; 
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = opp.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.ApprovalStatus__c = 'Approved';
        Qt.MarginApprovalStatus__c = 'Not Submitted';
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        qtList.add(Qt);
        Insert qtList;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.Product2Id = pd.id;
        qli.UnitPrice = 100;
        qli.Quantity = 10;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        insert qli; 
        
        ContentVersion cv = new ContentVersion(VersionData = EncodingUtil.base64Decode('Test'),Title = 'Test',PathOnClient = 'Test');
        insert cv;
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id].ContentDocumentId;
        cdl.LinkedEntityId = opp.Id;
        cdl.ShareType = 'V';
        insert cdl;
                
        //opp.Document_Type__c = 'MAF';
        opp.SyncedQuoteId = Qt.Id; 
        Update opp;
        
        opp.stagename = 'Closed Won';
        opp.PONumber__c = '12132';
        opp.PORecievedDate__c = system.today();
        opp.QuoteNoinPO__c = true;
        opp.QuotevsPOValidation__c = true;
        opp.QuotePartcodeQtyvsPOPartcodeQty__c = true;
        opp.BillingAdress__c = true;
        opp.ShippingAddress__c = true;
        Update opp;
        
        SAPCredentials__c sap = new SAPCredentials__c();
        sap.Name = 'Test';
        sap.CompanyDB__c = '3C3_181223';
        sap.EndPoint__c = 'https://hanab1s-vm.skysurge.in:50000/b1s/v1/Login';
        sap.Password__c = 'Tctip$24Sap';
        sap.SAPSeries__c = '100';
        sap.UserName__c = 'skysurge\\\\TCTIP01';
        insert sap;
        
        Test.startTest();
        String json = '';
        json = '{"odata.metadata": "https://hanab1s-vm.skysurge.in:50000/b1s/v1/$metadata#B1Sessions/@Element","SessionId": "52627df4-9ab6-11ef-8000-0022486e3f8e","Version": "1000190","SessionTimeout": 30}';
            
        MockHttpResponseGenerator fakeResponse = new MockHttpResponseGenerator(200,json);
        Test.setMock(HttpCalloutMock.class, fakeResponse);
        SyncQuoteController.Request wrp = new SyncQuoteController.Request();
        wrp.quoteId = Qt.Id;
        wrp.preSaleOrder = true;
        List<String> data1 = SyncQuoteController.sendSalesQuote(new List<SyncQuoteController.Request>{wrp});
        Test.stopTest();
    }
}