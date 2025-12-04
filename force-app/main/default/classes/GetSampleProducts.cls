public class GetSampleProducts {
    @AuraEnabled
	Public Static List<Product2> getActiveProducts(Id recordId,String searchKey,Integer limitSize, Integer offset)
    {
        system.debug('---'+searchKey);
        if(searchKey !='' && searchKey !=null)
        {
            List<Product2> productList;
            Set<Id> addedProductIds = new Set<Id>();
            string query1 = 'SELECT Id,Product__c,Sample__c from SampleItem__c WHERE Sample__c = :recordId';
            for(SampleItem__c objSampleItem : Database.query(query1))
            {
                addedProductIds.add(objSampleItem.Product__c);                       
            }
            Id priceBookId = [SELECT Id FROM PriceBook2 WHERE Name ='Latest 3c3 Price Book' LIMIT 1].Id;
            String query = 'SELECT Id,Name,ProductCode,Family,Description,Cost_Price__c,SIPrice__c,Type__c,DistributorPrice__c,Weight__c,StartDate__c,EndDate__c FROM Product2';       
            if (String.isNotEmpty(searchKey)) {
                String key = searchKey + '%';
                system.debug('--key--'+key);
                productList = [SELECT Id,Name,ProductCode,Family,Description,Cost_Price__c,SIPrice__c,Type__c,DistributorPrice__c,Weight__c,StartDate__c,EndDate__c 
                               FROM Product2
                               WHERE ProductCode LIKE :key
                               AND Id IN (SELECT Product2Id FROM PriceBookEntry WHERE IsActive = true AND Product2Id Not IN :addedProductIds AND Pricebook2Id =: priceBookId)
                               AND IsActive = true
                               LIMIT :limitSize
                               OFFSET :offset];
                 system.debug('---'+productList.size());
            }
            return productList;
        }else{
            Set<Id> addedProductIds = new Set<Id>();
            String query;
            
            query = 'SELECT Id,Product__c,Sample__c from SampleItem__c WHERE Sample__c = :recordId';
            for(SampleItem__c objSampleItem : Database.query(query))
            {
                addedProductIds.add(objSampleItem.Product__c);                       
            }
            Id priceBookId = [SELECT Id FROM PriceBook2 WHERE Name ='Latest 3c3 Price Book' LIMIT 1].Id;
            /*for(PriceBookEntry objPriceBook : [SELECt Id,Product2Id 
                                               FROM PriceBookEntry
                                               WHERE IsActive = true
                                               AND Product2Id Not IN :addedProductIds
                                               AND Pricebook2Id =: priceBookId])
            {
                productIds.add(objPriceBook.Product2Id);           
            }*/
            List<Product2> productList = [SELECT Id,Name,ProductCode,Family,Description,Cost_Price__c,SIPrice__c,Type__c,DistributorPrice__c,Weight__c,StartDate__c,EndDate__c 
                                          FROM Product2
                                          WHERE Id IN (SELECT Product2Id FROM PriceBookEntry WHERE IsActive = true AND Product2Id Not IN :addedProductIds AND Pricebook2Id =: priceBookId)
                                          AND Id Not IN :addedProductIds
                                          AND IsActive = true
                                          Order By ProductCode ASC
                                          LIMIT :limitSize
                                     	  OFFSET :offset];
            system.debug('---'+productList.size());
            return productList;
        }
    }
    @Auraenabled
	Public Static void saveSamples(Id recordId,List<Product2> lstProducts)
    {
        system.debug('--'+lstProducts);
        List<SampleItem__c> sampleItemList = new List<SampleItem__c>();
        for(Product2 objProduct : lstProducts){
            SampleItem__c sampleItem = new SampleItem__c();
            if (objProduct.Name.length() > 80) {
                sampleItem.Name = objProduct.Name.substring(0, 80);
            } else {
                sampleItem.Name = objProduct.Name;
            }
            sampleItem.Sample__c = recordId;
            sampleItem.Product__c = objProduct.id;
            sampleItem.Quantity__c = objProduct.Weight__c;
            sampleItem.SampleRequireDate__c = objProduct.StartDate__c;
            sampleItem.Type__c = objProduct.Type__c;
            sampleItemList.add(sampleItem);
        }
        system.debug('--'+sampleItemList);
        if(!sampleItemList.isEmpty()){
            insert sampleItemList;
        }
        
        Approval.ProcessSubmitRequest request = new Approval.ProcessSubmitRequest();        
        request.setObjectId(recordId);
        request.setProcessDefinitionNameOrId('Sample_Approval_Process');
        //request.setSkipEntryCriteria(true);
        Approval.ProcessResult result = Approval.process(request);
        if (result.isSuccess()) {
            System.debug('Record submitted for approval successfully.');
        } else {
            System.debug('Failed to submit record for approval: ' + result.getErrors());
        }
    }
}