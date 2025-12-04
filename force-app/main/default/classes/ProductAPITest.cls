@isTest
public class ProductAPITest {
	static testMethod void productsAPITestMethod() 
    {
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
        
        Pricebook2 pcb = new Pricebook2();
        pcb.IsActive = true;
        pcb.Name = 'Latest 3c3 Price Book';
        insert pcb;
        
        PricebookEntry ppe = new PricebookEntry();
        ppe.Product2Id =pd.Id;
        ppe.UnitPrice = 1400;
        ppe.Pricebook2Id = standardPricebook.id;
        ppe.IsActive = true;
        ppe.MSPMargin__c = 10;
        insert ppe;
        
        PricebookEntry PriceEntry = new PricebookEntry();
        PriceEntry.Product2Id =pd.Id;
        PriceEntry.UnitPrice = 1400;
        PriceEntry.Pricebook2Id = pcb.Id;
        PriceEntry.IsActive = true;
        PriceEntry.MSPMargin__c = 10;
        insert PriceEntry;
        
        pd.IsActive = true;
        update pd;
        
        String json = '';
        json = '{"FromDate" :"'+system.now().format('YYYY-MM-dd')+'","ToDate" :"'+system.now().format('YYYY-MM-dd')+'"}';  

        Test.startTest();
            RestRequest request = new RestRequest();
            RestResponse responseRest = new RestResponse();
            request.requestURI = '/services/apexrest/ItemCodes/';
            request.httpMethod = 'POST';
            request.requestBody = Blob.valueof(json);
            RestContext.request = request;
            RestContext.response = responseRest;
            request.requestBody = Blob.valueof(json);
            RestContext.request = request;
            RestContext.response = responseRest;
            ProductAPI.Response data = ProductAPI.getProducts();
        Test.stopTest();
    }
}