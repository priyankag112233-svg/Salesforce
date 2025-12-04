public class GetProducts {
    @InvocableMethod
	Public Static List<List<Product2>> getActiveProducts(List<Id> accountIds)
    {
        Set<Id> productIds = new Set<Id>();
        Set<Id> addedProductIds = new Set<Id>();
        for(RateContract__c objRateCont : [SELECT Id,Product__c,Account__c 
                                           FROM RateContract__c
                                           WHERE Account__c =:accountIds])
        {
        	addedProductIds.add(objRateCont.Product__c);                       
        }
        Id priceBookId = [SELECT Id FROM PriceBook2 WHERE Name ='Latest 3c3 Price Book' LIMIT 1].Id;
        for(PriceBookEntry objPriceBook : [SELECt Id,Product2Id 
                                           FROM PriceBookEntry
                                           WHERE IsActive = true
                                           AND Pricebook2Id =: priceBookId])
        {
			productIds.add(objPriceBook.Product2Id);           
        }
        if(!productIds.isEmpty())
        {
            List<Product2> productList = [SELECT Id,Name,ProductCode,Family,Description,Cost_Price__c,SIPrice__c,DistributorPrice__c,Weight__c 
                                          FROM Product2
                                          WHERE Id =: productIds
                                          AND Id Not IN :addedProductIds
                                          AND IsActive = true];
            return new List<List<Product2>>{productList};
        }else
        {
            return null;
        }
    }
}