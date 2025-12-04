//GetProductsTest 
public class RateContractController {
    @AuraEnabled
	Public Static List<Product2> getActiveProducts(Id recordId,String searchKey,Integer limitSize, Integer offset)
    {
        system.debug('---'+searchKey);
        if(searchKey !='' && searchKey !=null)
        {
            List<Product2> productList;
            Set<Id> addedProductIds = new Set<Id>();
            for(RateContract__c objRateCont : [SELECT Id,Product__c,Account__c 
                                               FROM RateContract__c
                                               WHERE Account__c =:recordId])
            {
                addedProductIds.add(objRateCont.Product__c);                       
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
            
            for(RateContract__c objRateCont : [SELECT Id,Product__c,Account__c 
                                               FROM RateContract__c
                                               WHERE Account__c =:recordId])
            {
                addedProductIds.add(objRateCont.Product__c);                       
            }
            Id priceBookId = [SELECT Id FROM PriceBook2 WHERE Name ='Latest 3c3 Price Book' LIMIT 1].Id;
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
    @InvocableMethod(label='Get RC Products')
	Public Static List<List<RateContract__c>> getRCProducts(List<Id> recordId)
    {
        system.debug('--recordId--'+recordId);
        Partner__c objPartner  = [SELECT Id,Distributor__c,PartnerName__c,Opportunity__c,Account__c 
                                  FROM Partner__c 
                                  WHERE Id =:recordId LIMIT 1];
        system.debug('--objPartner--'+objPartner);
        Set<String> addedProductIds = new Set<String>();
        for(RateContract__c objRateCont : [SELECT Id,Product__c,Account__c,ProductCode__c
                                           FROM RateContract__c
                                           WHERE PartnerDistributor__c =:objPartner.Id
                                           AND (Account__c =:objPartner.Distributor__c OR Account__c =:objPartner.PartnerName__c)])
        {
            addedProductIds.add(objRateCont.ProductCode__c);                       
        }
        system.debug('--addedProductIds--'+addedProductIds.size());
        List<RateContract__c> lstRateConts = [SELECT Id,ProductName__c,Product__c,Account__c,PartnerDistributor__c,ProductCode__c,CustomerTransferPrice__c,DistributorTransferPrice__c,SITransferPrice__c,BuyingPrice__c
                                              FROM RateContract__c
                                              WHERE Account__c =:objPartner.Account__c
                                              AND ProductCode__c Not In :addedProductIds];
        
        List<List<RateContract__c>> rateContractList = new List<List<RateContract__c>>();
        rateContractList.add(lstRateConts);
        return rateContractList;                                           
    }
    @Auraenabled
	Public Static void saveRateContracts(Id recordId,List<Product2> lstProducts)
    {
        system.debug('--'+lstProducts);
        List<RateContract__c> rateContractList = new List<RateContract__c>();
        Account objAccount = [SELECT Id,Name,RateContractStatus__c,RateContractStartDate__c,RateContractEndDate__c,RCRevisedCount__c,ContractStatus__c
                              FROM Account 
                              WHERE Id =:recordId];
        for(Product2 objProduct : lstProducts){
            RateContract__c objRateCont = new RateContract__c();
            if(objProduct.Name.length() > 80)
            {
                objRateCont.Name = objProduct.Name.substring(0, 80);
            }else{
                objRateCont.Name = objProduct.Name;
            }
            objRateCont.Account__c = recordId;
            objRateCont.Product__c = objProduct.id;
            objRateCont.Quantity__c = objProduct.Weight__c;
            objRateCont.CustomerTransferPrice__c = objProduct.Cost_Price__c;
            if(objAccount.RateContractStatus__c == 'Approved'){
                objRateCont.AddOnProduct__c = true;
            }
            rateContractList.add(objRateCont);
        }
        system.debug('--'+rateContractList);
        if(!rateContractList.isEmpty()){
            insert rateContractList;
        }
        if(objAccount.RCRevisedCount__c !=null && objAccount.RateContractStatus__c == 'Approved'){
            objAccount.RCRevisedCount__c = objAccount.RCRevisedCount__c+1;
            objAccount.RateContractStatus__c = '';
            update objAccount;
        }else if(objAccount.RateContractStatus__c == 'Approved'){
            objAccount.RCRevisedCount__c = 1;
            objAccount.RateContractStatus__c = '';
            update objAccount;
        }
        
        date today = system.today();
        if(objAccount.RateContractStartDate__c != null && objAccount.RateContractEndDate__c !=null && objAccount.RateContractEndDate__c >= today && objAccount.ContractStatus__c == 'Closed Won'){
            Approval.ProcessSubmitRequest request = new Approval.ProcessSubmitRequest();        
            request.setObjectId(recordId);
            request.setComments('New RC Product Added.');
            request.setProcessDefinitionNameOrId('Rate_Contract_Approval');
            Approval.ProcessResult result = Approval.process(request);
            if (result.isSuccess()) {
                System.debug('Record submitted for approval successfully.');
            } else {
                System.debug('Failed to submit record for approval: ' + result.getErrors());
            }
        }
    }
    @AuraEnabled
	Public Static List<RateContract__c> getPartnerRCProducts(Id recordId)
    {
        system.debug('--recordId--'+recordId);
        Partner__c objPartner  = [SELECT Id,Distributor__c,PartnerName__c,Opportunity__c,Account__c 
                                  FROM Partner__c 
                                  WHERE Id =:recordId LIMIT 1];
        system.debug('--objPartner--'+objPartner);
        Set<String> addedProductIds = new Set<String>();
        for(RateContract__c objRateCont : [SELECT Id,Product__c,Account__c,ProductCode__c
                                           FROM RateContract__c
                                           WHERE PartnerDistributor__c =:objPartner.Id
                                           AND (Account__c =:objPartner.Distributor__c OR Account__c =:objPartner.PartnerName__c)])
        {
            addedProductIds.add(objRateCont.ProductCode__c);                       
        }
        system.debug('--addedProductIds--'+addedProductIds.size());
        List<RateContract__c> lstRateConts = new List<RateContract__c>();
        for(RateContract__c objRC : [SELECT Id,ProductName__c,Product__c,Account__c,PartnerDistributor__c,ProductCode__c,CustomerTransferPrice__c,DistributorTransferPrice__c,SITransferPrice__c,BuyingPrice__c
                                     FROM RateContract__c
                                     WHERE Account__c =:objPartner.Account__c
                                     AND ProductCode__c Not In :addedProductIds])
        {
            objRC.DistributorTransferPrice__c = objRC.CustomerTransferPrice__c; 
            objRC.SITransferPrice__c = objRC.CustomerTransferPrice__c; 
            lstRateConts.add(objRC);
        }
        system.debug('--lstRateConts--'+lstRateConts);
        return lstRateConts;    
    }
    @Auraenabled
	Public Static void savePartnerRateContracts(Id recordId,List<RateContract__c> lstRCProducts)
    {
        system.debug('--'+lstRCProducts);
        List<RateContract__c> rateContractList = new List<RateContract__c>();
        Partner__c objPartner  = [SELECT Id,Distributor__c,PartnerName__c,Opportunity__c,Account__c 
                                  FROM Partner__c 
                                  WHERE Id =:recordId LIMIT 1];
        for(RateContract__c objRC : lstRCProducts){
            RateContract__c objRateCont = objRC;
            objRateCont.id = null;
            objRateCont.PartnerDistributor__c = objPartner.id;
            if(objPartner.Distributor__c != null){
                objRateCont.Account__c = objPartner.Distributor__c;
                objRateCont.DistributorTransferPrice__c = objRC.DistributorTransferPrice__c;
            }else if(objPartner.Distributor__c != null){
                objRateCont.Account__c = objPartner.PartnerName__c;
                objRateCont.SITransferPrice__c = objRC.DistributorTransferPrice__c;
            }
            rateContractList.add(objRateCont);
        }
        system.debug('--'+rateContractList);
        if(!rateContractList.isEmpty()){
            insert rateContractList;
            Approval.ProcessSubmitRequest request = new Approval.ProcessSubmitRequest();        
            request.setObjectId(recordId);
            request.setComments('New Products Added.');
            request.setProcessDefinitionNameOrId('RC_Partner_Approval');
            Approval.ProcessResult result = Approval.process(request);
            if (result.isSuccess()) {
                System.debug('Record submitted for approval successfully.');
            } else {
                System.debug('Failed to submit record for approval: ' + result.getErrors());
            }
        }
    }
}