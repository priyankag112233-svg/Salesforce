@RestResource(urlMapping='/ItemCodes/*')
global class ProductAPI {
	@HttpGet
    global static Response getProducts()
    {
        RestRequest request = RestContext.request;
        String jsonReqMsg = request.requestBody.toString().trim();
        Request objRequest = New Request();
        objRequest = (Request)JSON.deserializeStrict(jsonReqMsg,Request.class);
        Response ObjResponse = new Response();
        list<ItemDetails> itemList = new list<ItemDetails>();
        Set<Id> productIds = new Set<Id>();
        if(objRequest.FromDate !=null && objRequest.ToDate !=null)
        {
            Id priceBookId = [SELECT Id FROM PriceBook2 WHERE Name ='Latest 3c3 Price Book' LIMIT 1].Id;
            for(PriceBookEntry objPriceBook : [SELECt Id,Product2Id 
                                               FROM PriceBookEntry
                                               WHERE IsActive = true
                                               AND Pricebook2Id =: priceBookId
                                               AND Product2.SAPItemCode__c =''])
            {
                productIds.add(objPriceBook.Product2Id);           
            }
            for(Product2 objProduct : [SELECT Id,Name,DrawingNo__c,ProductCode,Family,HSN_Code__c,Type__c,IsActive,Description,UoM__c,(SELECT Id,UnitPrice,MSPMargin__c FROM PricebookEntries WHERE Pricebook2.Name ='Latest 3c3 Price Book')
                                      FROM Product2 
                                      WHERE SAPItemCode__c = ''
                                      AND IsActive =true 
                                      AND Id =: productIds
                                      AND DAY_ONLY(CreatedDate) >= :objRequest.FromDate 
                                      AND DAY_ONLY(CreatedDate) <= :objRequest.ToDate])
            {
                ItemDetails objItem = new ItemDetails();
                objItem.ItemName = objProduct.Name;
                objItem.ItemCode = objProduct.ProductCode;
                objItem.ItemFamily = objProduct.Family;
                objItem.HSNCode = objProduct.HSN_Code__c;
                objItem.ItemType = objProduct.Type__c;
                objItem.Description = objProduct.Description;
                objItem.Price = 0;
                objItem.MSPMargin = 0;
                objItem.UoM = objProduct.UoM__c;
                objItem.DrawingNo = objProduct.DrawingNo__c;
                itemList.add(objItem);
            }
        }
        ObjResponse.data = itemList;
        return ObjResponse;
    }
    global class Response
    {
        global list<ItemDetails> data;
    }
    global class ItemDetails  
    {  
        public string ItemName;
        public string ItemCode;
        public string ItemFamily;
        public string HSNCode;
        public string ItemType;
        public string Description;
        public Decimal Price;
        public Decimal MSPMargin;
        public string UoM;
        public string DrawingNo;
    }
    global class Request
    {
        public Date FromDate;
        public Date ToDate;
    }
}