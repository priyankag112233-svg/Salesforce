public class UploadOpportunityProducts 
{
    @AuraEnabled
    public static String readCSVFile(Id idContentDocument)
    {
        //list<OpportunityLineItem> lstOppProductsToInsert = new list<OpportunityLineItem>();
        Map<Id,OpportunityLineItem> mapOppProductsToInsert = new Map<Id,OpportunityLineItem>();
        String ProductCodes;
        if(idContentDocument != null)
        {
            String opportunityId='';
            For(ContentDocumentLink objDocLink : [SELECT Id,Contentdocumentid,LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId =:idContentDocument])
            {
                if(String.valueof(objDocLink.LinkedEntityId).StartsWith('006'))
                {
                    opportunityId = objDocLink.LinkedEntityId;
                }
            }
            // getting File Data based on document id 
            ContentVersion objVersion = [SELECT Id,Contentdocumentid, VersionData FROM ContentVersion WHERE ContentDocumentId =:idContentDocument];
            // split the file data
            list<String> lstCSVLines = objVersion.VersionData.toString().split('\n');
            ContentDocument Objcontent = new ContentDocument();
            Objcontent.id = objVersion.Contentdocumentid;
            delete Objcontent;
            set<String> setProductCodes = New Set<String>();
            for(Integer i = 1; i < lstCSVLines.size(); i++){
                list<String> csvRowData = lstCSVLines[i].split(',');
                system.debug('--'+csvRowData);
                system.debug('-code-'+csvRowData[1]);
                setProductCodes.add(csvRowData[1]);
            }
            Map<string,OpportunityLineitem> MapoppLineitems = New map<String,OpportunityLineitem>();
            for(OpportunityLineitem Oppitem : [select id,Quantity,Product2id,Product2.ProductCode from OpportunityLineitem where Product2.ProductCode =:setProductCodes and OpportunityId=:opportunityId])
            {
                MapoppLineitems.put(Oppitem.Product2.ProductCode,Oppitem);
            }
            Map<String,Product2> mapProducts = New Map<String,Product2>();
            Map<Id,PricebookEntry> mapPriceBookEntry = New Map<Id,PricebookEntry>();
            for(Product2 objProduct : [SELECT id,name,ProductCode,(select id,UnitPrice from PricebookEntries where Pricebook2.Name='Latest 3c3 Price Book') from Product2 where ProductCode =:setProductCodes and IsActive =true and id in (select product2id from pricebookentry)])
            {
                mapProducts.put(objProduct.ProductCode,objProduct);
                if(objProduct.PricebookEntries.size() > 0)
                {
                    mapPriceBookEntry.put(objProduct.id,objProduct.PricebookEntries[0]);
                }
            }
            for(Integer i = 1; i < lstCSVLines.size(); i++){
                list<String> csvRowData = lstCSVLines[i].split(',');
                if(mapProducts.containskey(csvRowData[1]))
                {
                    if(MapoppLineitems.containskey(csvRowData[1]))
                    {
                        OpportunityLineItem objoppProduct = MapoppLineitems.get(csvRowData[1]);
                        objoppProduct.Quantity = Integer.valueof(csvRowData[2]);
                        //lstOppProductsToInsert.add(objoppProduct);
                        mapOppProductsToInsert.put(objoppProduct.product2Id,objoppProduct);
                    }else
                    {
                        OpportunityLineItem objoppProduct = new OpportunityLineItem();
                        objoppProduct.product2Id = mapProducts.get(csvRowData[1]).Id;
                        objoppProduct.OpportunityId = opportunityId;
                        objoppProduct.Quantity = Integer.valueof(csvRowData[2]);
                        objoppProduct.Description = csvRowData[3];
                        if(mapPriceBookEntry.containskey(objoppProduct.product2Id))
                        {
                            objoppProduct.UnitPrice = mapPriceBookEntry.get(objoppProduct.product2Id).UnitPrice;
                            objoppProduct.PricebookEntryId = mapPriceBookEntry.get(objoppProduct.product2Id).Id;
                            //lstOppProductsToInsert.add(objoppProduct);
                            mapOppProductsToInsert.put(objoppProduct.product2Id,objoppProduct);
                        }else
                        {
                            system.debug('pricebook entry--'+mapProducts.get(csvRowData[1]).ProductCode);
                            if(ProductCodes == '' || ProductCodes == null)
                            {
                                ProductCodes = csvRowData[1];
                            }else
                            {
                                ProductCodes = ProductCodes+','+csvRowData[1];
                            }
                        }
                    }
                }else
                {
                    if(ProductCodes == '' || ProductCodes == null)
                    {
                        ProductCodes = csvRowData[1];
                    }else
                    {
                        ProductCodes = ProductCodes+','+csvRowData[1];
                    }
                }
                
            }
            try{    
                if(!mapOppProductsToInsert.isEmpty()) {
                    Database.upsert(mapOppProductsToInsert.values());
                }
            }
            catch (Exception ex) {
                system.debug('--message--'+ex.getMessage());
                throw new AuraHandledException(ex.getMessage());
            } 
        }
        if(ProductCodes !='' && ProductCodes != null)
        {
            return ProductCodes;  
        }else
        {
            return 'Success';
        }
    }
    @AuraEnabled
    public static string updateAllProductsAdded(String recordId,Boolean allProductsAdded,Boolean specialPrice,Boolean specialPriceRequested,string comments)
    {
        Opportunity objopp = New Opportunity(Id=recordId);
        if(allProductsAdded == true)
        {
            objopp.AllProductsAdded__c = true;
        }
        if(specialPrice == true)
        {
            objopp.SpecialPriceUpdated__c = true;
            objopp.SpecialPriceUpdatedComments__c = comments;
        }
        if(specialPriceRequested == true)
        {
            objopp.SpecialPriceRequested__c = true;
            objopp.SpecialPriceComments__c = comments;
        }
        List<Opportunity> listOpportunity = New List<Opportunity>();
        listOpportunity.add(objopp);
        List<Database.SaveResult> updateResults = Database.update(listOpportunity, false);
        string message;
        for(Integer i=0;i<updateResults.size();i++){
            if (updateResults.get(i).isSuccess()){
                updateResults.get(i).getId();
        		message = 'Success';
            }else if (!updateResults.get(i).isSuccess()){
                // DML operation failed
                Database.Error error = updateResults.get(i).getErrors().get(0);
                message = error.getMessage();
             }
        }
        return message;
    }
    @AuraEnabled(Cacheable = true)
    public static string getProducts(String recordId)
    {
        Opportunity objOpportunity = [SELECT Id,(SELECT Id,Product2.Name,Product2.Productcode,ListPrice,UnitPrice,MSPMargin__c,GrossMargin__c,SpecialMargin__c,TotalPrice,Quantity,BuyingPrice__c
                                                 FROM OpportunityLineItems)
                          FROM Opportunity 
                          WHERE Id =: recordId];
        integer count = 0;
        string jSonRequest;
        for(OpportunityLineItem objLineitem : objOpportunity.OpportunityLineItems)
        {
            JSONGenerator genJson = JSON.createGenerator(true);
            genJson.writeStartObject();
            count = count+1;
            genJson.writeNumberField('Sl No', count);
            if(!string.isBlank(objLineitem.Product2.Productcode)) { genJson.writeStringField('Product Code', objLineitem.Product2.Productcode); } else { genJson.writeStringField('Product Code', '');}
            if(!string.isBlank(objLineitem.Product2.Name)) { genJson.writeStringField('Product Name', objLineitem.Product2.Name); } else { genJson.writeStringField('Product Name', '');}
            if(objLineitem.ListPrice != null) { genJson.writeNumberField('MSP', objLineitem.ListPrice); } else { genJson.writeNumberField('MSP', 0);}
            if(objLineitem.UnitPrice != null) { genJson.writeNumberField('Sales Price', objLineitem.UnitPrice); } else { genJson.writeNumberField('Sales Price', 0);}    
            if(objLineitem.MSPMargin__c != null) { genJson.writeNumberField('MSP Margin', objLineitem.MSPMargin__c); } else { genJson.writeNumberField('MSP Margin', 0);}    
            if(objLineitem.GrossMargin__c != null) { genJson.writeNumberField('Gross Margin', objLineitem.GrossMargin__c); } else { genJson.writeNumberField('Gross Margin', 0);}    
            if(objLineitem.TotalPrice != null) { genJson.writeNumberField('Total Value', objLineitem.TotalPrice); } else { genJson.writeNumberField('Total Value', 0);}    
            if(objLineitem.Quantity != null) { genJson.writeNumberField('Quantity', objLineitem.Quantity); } else { genJson.writeNumberField('Quantity', 0);}    
            if(objLineitem.BuyingPrice__c != null) { genJson.writeNumberField('Buying Price', objLineitem.BuyingPrice__c); } else { genJson.writeNumberField('Buying Price', 0);}    
            if(objLineitem.SpecialMargin__c != null) { genJson.writeNumberField('Special Price Margin', objLineitem.SpecialMargin__c); } else { genJson.writeNumberField('Special Price Margin', 0);}    
            if(jSonRequest==null)
            {
                jSonRequest = genJson.getAsString();
            }
            else
            {
                jSonRequest = jSonRequest + ',' +genJson.getAsString();
            }
        }   
        jSonRequest = '['+jSonRequest +']';   
        system.debug('--jSonRequest--'+jSonRequest);
        return jSonRequest;
    }
}