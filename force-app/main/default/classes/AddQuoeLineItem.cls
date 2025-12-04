public class AddQuoeLineItem {
	@InvocableMethod
    Public Static void creaeQuoteItems(List<Id> OpporunityIds)
    {
        if(!OpporunityIds.isEmpty()){
            List<QuoteLineItem> quoteItemList = new List<QuoteLineItem>();
            Quote objQuote = [SELECT Id FROM Quote WHERE OpportunityId =:OpporunityIds Order By CreatedDate Desc LIMIT 1];
            Map<Id,QuoteLineItem> mapQuoteItems = new Map<Id,QuoteLineItem>();
            for(QuoteLineItem quoteItem : [SELECT Id,QuoteId,Product2Id,Quantity,UnitPrice,PricebookEntryId,TotalPrice,OpportunityLineItemId FROM QuoteLineItem WHERE QuoteId =:objQuote.Id]){
                mapQuoteItems.put(quoteItem.OpportunityLineItemId,quoteItem);
            }
            system.debug('--mapQuoteItems--'+mapQuoteItems.values().size());
            system.debug('--mapQuoteItems--'+mapQuoteItems.values());
            for(OpportunityLineItem oppItem : [SELECT Id,OpportunityId,ProductFamily__c,MOQApprovalRequired__c,MOQApproval__c,Product2Id,Quantity,UnitPrice,PricebookEntryId,TotalPrice FROM OpportunityLineItem WHERE OpportunityId =:OpporunityIds]){
                system.debug('--oppItem--'+oppItem);
                if((oppItem.MOQApprovalRequired__c == true && oppItem.MOQApproval__c =='Approved') || oppItem.MOQApprovalRequired__c == false)
                {
                    if(mapQuoteItems.containsKey(oppItem.Id) && mapQuoteItems.get(oppItem.Id).TotalPrice != oppItem.TotalPrice){
                        QuoteLineItem quoteItem = mapQuoteItems.get(oppItem.Id);
                        quoteItem.Quantity = oppItem.Quantity;
                        quoteItem.UnitPrice = oppItem.UnitPrice;
                        quoteItemList.add(quoteItem);
                        system.debug('--quoteItem--'+quoteItem);
                    }else if(!mapQuoteItems.containsKey(oppItem.Id)){
                        QuoteLineItem quoteItem = new QuoteLineItem();
                        quoteItem.Quantity = oppItem.Quantity;
                        quoteItem.UnitPrice = oppItem.UnitPrice;
                        quoteItem.Product2Id = oppItem.Product2Id;
                        quoteItem.QuoteId = objQuote.Id;
                        quoteItem.PricebookEntryId = oppItem.PricebookEntryId;
                        quoteItem.OpportunityLineItemId = oppItem.id;
                        quoteItemList.add(quoteItem);
                        system.debug('--quoteItemInsert--'+quoteItem);
                    }
                }
            }
            system.debug('--quoteItemList--'+quoteItemList);
            if(!quoteItemList.isEmpty()){
                upsert quoteItemList;
                /*try {
                    upsert quoteItemList;
                    System.debug('Successfully inserted ' + quoteItemList.size() + ' Product2 records.');
                } catch (DmlException e) {
                    System.debug('Error during insert: ' + e.getMessage());
                }*/
            }
        }
    }
}