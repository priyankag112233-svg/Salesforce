public class QuoteLineItemTriggerHandler 
{
    Public static Boolean stopRecurssion = true;
	public static void updateMargins(List<QuoteLineItem> listQuoteItems)
    {
        Set<Id> quoteIds = New Set<Id>();
        for(QuoteLineItem objQuoteItem : listQuoteItems)
        {
            system.debug('--objQuoteItem--'+objQuoteItem);
            quoteIds.add(objQuoteItem.QuoteId);
        }
        system.debug('--quoteIds--'+quoteIds);
        Map<Id,Quote> mapQuotes = New Map<Id,Quote>();
        Map<Id,Decimal> mapMSPItems = New Map<Id,Decimal>();
        Map<Id,Decimal> mapGrossItems = New Map<Id,Decimal>();
        for(QuoteLineItem objQuoteItem : [SELECT Id,TotalPrice,Quantity,UnitPrice,ListPrice,QuoteId,MSP_Margin__c,GrossMargin__c 
                                          FROM QuoteLineItem 
                                          WHERE QuoteId=:quoteIds
                                          AND Part_Code__c !='FR01'])
        {
            system.debug('--objQuoteItem--'+objQuoteItem);
            if(!mapMSPItems.containskey(objQuoteItem.QuoteId))
            {
                mapMSPItems.put(objQuoteItem.QuoteId,objQuoteItem.Quantity*objQuoteItem.ListPrice);
            }else
            {
                mapMSPItems.put(objQuoteItem.QuoteId,mapMSPItems.get(objQuoteItem.QuoteId)+(objQuoteItem.Quantity*objQuoteItem.ListPrice));
            }
            if(!mapGrossItems.containskey(objQuoteItem.QuoteId))
            {
                mapGrossItems.put(objQuoteItem.QuoteId,objQuoteItem.TotalPrice);
            }else
            {
                mapGrossItems.put(objQuoteItem.QuoteId,mapGrossItems.get(objQuoteItem.QuoteId)+(objQuoteItem.TotalPrice));
            }
            if(mapQuotes.containskey(objQuoteItem.QuoteId))
            {
                Quote objQuote = New Quote();
                objQuote.Id = objQuoteItem.QuoteId;
                objQuote.AllItemsUnderMSP__c = mapQuotes.get(objQuoteItem.QuoteId).AllItemsUnderMSP__c;
                if(objQuoteItem.ListPrice > objQuoteItem.UnitPrice){
                    objQuote.AllItemsUnderMSP__c = true;
                }else if(mapQuotes.get(objQuoteItem.QuoteId).AllItemsUnderMSP__c != true){
                    objQuote.AllItemsUnderMSP__c = false;
                }
                objQuote.MSPMargin__c = mapQuotes.get(objQuoteItem.QuoteId).MSPMargin__c+((objQuoteItem.MSP_Margin__c*objQuoteItem.Quantity*objQuoteItem.ListPrice)/100);
                objQuote.GrossMargin__c = mapQuotes.get(objQuoteItem.QuoteId).GrossMargin__c+((objQuoteItem.GrossMargin__c*objQuoteItem.TotalPrice)/100);
                mapQuotes.put(objQuoteItem.QuoteId,objQuote);
            }else
            {
                Quote objQuote = New Quote();
                objQuote.Id = objQuoteItem.QuoteId;
                if(objQuoteItem.ListPrice > objQuoteItem.UnitPrice){
                    objQuote.AllItemsUnderMSP__c = true;
                }else{
                    objQuote.AllItemsUnderMSP__c = false;
                }
                objQuote.MSPMargin__c = (objQuoteItem.MSP_Margin__c*objQuoteItem.Quantity*objQuoteItem.ListPrice)/100;
                objQuote.GrossMargin__c = (objQuoteItem.GrossMargin__c*objQuoteItem.TotalPrice)/100;
                mapQuotes.put(objQuoteItem.QuoteId,objQuote);
            }
        }
        for(Id quoteid : mapQuotes.keyset())
        {
            if(mapMSPItems.containskey(quoteid))
            {
                Quote objQuote = New Quote();
                objQuote.Id = quoteid;
                objQuote.AllItemsUnderMSP__c = mapQuotes.get(quoteid).AllItemsUnderMSP__c;
                objQuote.MSPMargin__c = (mapQuotes.get(quoteid).MSPMargin__c/mapMSPItems.get(quoteid))*100;
                objQuote.GrossMargin__c = (mapQuotes.get(quoteid).GrossMargin__c/mapGrossItems.get(quoteid))*100;
                mapQuotes.put(quoteid,objQuote);
            }
        }
        system.debug('--mapQuotes--'+mapQuotes);
        update mapQuotes.values();
        stopRecurssion = false;
    }
}