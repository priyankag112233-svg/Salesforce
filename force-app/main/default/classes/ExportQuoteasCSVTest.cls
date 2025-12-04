@isTest
public class ExportQuoteasCSVTest 
{
	static testMethod void ExportcsvTestMethod()
    {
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
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='Test Account';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.Phone = '1234567890';
        Acc.Email__c = 'Manjunath.s@proseraa.com';
        Acc.Website = 'www.Salesforce.com';
        Acc.Industry = 'Telecom';
        Acc.AnnualRevenue = 100;
        Acc.Description = 'This is a Test class';
        Acc.BillingStreet = 'Bangalore';
        Acc.BillingCity = 'Hassan';
        Acc.BillingPostalCode = '265336';
        Acc.BillingState = 'Karnataka';
        Acc.BillingCountry = 'India';
        Acc.ShippingStreet = 'Banshankri';
        Acc.ShippingCity = 'Bangalore';
        Acc.ShippingPostalCode = '265336';
        Acc.ShippingState = 'Karnataka';
        Acc.ShippingCountry = 'India';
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
        insert o;
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        List<Quote> qtList= new List<Quote>();
        Quote Qt = new Quote();
        Qt.Name = 'System Integrator Quote';
        Qt.OpportunityId = o.Id;
        Qt.Prepared_Date__c = System.today();
        Qt.Valid_Date__c = System.today();
        Qt.Tax = 120;
        Qt.Tax_Calculation__c = 120;
        Qt.Pricebook2Id = Test.getStandardPricebookId();
        Qt.Quote_Prepared_for_End_User__c=true;
        Qt.BillingStreet = 'Bangalore';
        Qt.BillingCity = 'Hassan';
        Qt.BillingPostalCode = '265336';
        Qt.BillingState = 'Karnataka';
        Qt.BillingCountry = 'India';
        Qt.ShippingStreet = 'Banshankri';
        Qt.ShippingCity = 'Bangalore';
        Qt.ShippingPostalCode = '265336';
        Qt.ShippingState = 'Karnataka';
        Qt.ShippingCountry = 'India';
        qtList.add(Qt);
        Insert qtList;
        
        
        QuoteLineItem qli = new QuoteLineItem();
        qli.QuoteId = qtList[0].Id;
        qli.UnitPrice = 65454555.23;
        qli.Product2Id = pd.id;
        qli.Discount = 32;
        qli.Quantity = 5;
        qli.Description = pd.Description;
        qli.PricebookEntryId = ppe.Id;
        qli.Final_list_Price_Calculation__c = 10;
        qli.Final_Cost_Price_Calculation__c = 100;
        qli.Final_Price_Calculation__c = 120;
        qli.Individual_Amount_Calculation__c = 100;
        insert qli; 
        
        Test.startTest();
        ExportQuoteasCSV.getQuote(qtList[0].Id);
        Test.stopTest();
    }
}