@isTest (seeAllData=true)
public class UploadOpportunityProductsTest 
{
	static testMethod void checkOppProducts()
    {
        Product2 pd = new Product2();
        pd.Name = '1:2 C6 Port Splitter';
        pd.ProductCode = '156we50';
        pd.Family = 'Copper Products';
        insert pd;
        
        Product2 pd2 = new Product2();
        pd2.Name = '1:2 C11 Port Splitter';
        pd2.ProductCode = '1505012';
        pd2.Family = 'Copper Products';
        insert pd2;
        
        Pricebook2 objPricebook = [select Id, isactive from Pricebook2 where Name='Latest 3c3 Price Book'];
        
        Pricebook2 objstandardPricebook = [select Id, isactive from Pricebook2 where Name='Standard Price Book'];
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = objstandardPricebook.id;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        PricebookEntry ppe1 = new PricebookEntry();
        ppe1.Product2Id =pd.Id;
        ppe1.UnitPrice = 1400;
        ppe1.Pricebook2Id = objPricebook.id;
        ppe1.IsActive = true;
        ppe1.MSPMargin__c = 10;
        insert ppe1;
        
        PricebookEntry ppe2 = new PricebookEntry();
        ppe2.Product2Id =pd2.Id;
        ppe2.UnitPrice = 1400;
        ppe2.Pricebook2Id = objstandardPricebook.id;
        ppe2.IsActive = true;
        ppe2.MSPMargin__c = 10;
        insert ppe2;
        
        PricebookEntry ppe3 = new PricebookEntry();
        ppe3.Product2Id =pd2.Id;
        ppe3.UnitPrice = 1400;
        ppe3.Pricebook2Id = objPricebook.id;
        ppe3.IsActive = true;
        ppe3.MSPMargin__c = 10;
        insert ppe3;
        
        pd.IsActive = true;        
        pd2.IsActive = true;
        List<Product2> listproducts = New List<Product2>{pd,pd2};
        update listproducts;
        
        Id ProAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account Acc = new Account();
        Acc.Name='partnerAccountc Special Price';
        Acc.RecordTypeId = ProAccountRecordTypeId;
        Acc.BillingCity = 'Banglore';
        Acc.BillingCountry = 'India';
        Acc.Website = 'www.3c3.com';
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
        o.Pricebook2Id = objPricebook.id;
        insert o;
        
        OpportunityLineItem objoppitem= New OpportunityLineItem();
        objoppitem.OpportunityId = o.Id;
        objoppitem.Product2Id = pd.Id;
        objoppitem.UnitPrice = 100;
        objoppitem.Quantity =10;
        insert objoppitem;
        
        string fileData = 'S.No,Product Code,Quantity,Remarks,Product Name\n';
		fileData += '\t 1,15650,1,Test,1:2 C6 Port Splitter\n';
        fileData += '\t 2,15050,1,Test,1:2 C11 Port Splitter';
        ContentVersion cv = new ContentVersion(VersionData =Blob.valueOf(fileData),Title = 'Test',PathOnClient = 'Test');
        insert cv;
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id].ContentDocumentId;
        cdl.LinkedEntityId = o.Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        test.startTest();
        UploadOpportunityProducts.readCSVFile(cdl.ContentDocumentId);
        UploadOpportunityProducts.updateAllProductsAdded(o.Id,true,false,false,'Test');
        UploadOpportunityProducts.getProducts(o.Id);
        test.stopTest();
    }
}