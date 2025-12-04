public class QLIUpdate {
    
    public static void updateqli(List<QuoteLineItem> newqtlist){
        Set<String> productIdSet= new Set<String>();
        Map<String, Decimal> listpriceMap= new Map<String, Decimal>();
        Set<String> quoteIdSet= new Set<String>();
        Map<String, Boolean> QuoteMap= new Map<String, Boolean>();
        for(QuoteLineItem qt: newqtlist){
            if(qt.QuoteId!= null){
                quoteIdSet.add(qt.QuoteId);
            }
            if(qt.Product2Id!= null){
                productIdSet.add(qt.Product2Id);
            }
        }
        if(!quoteIdSet.isEmpty()){
            for(Quote quot: [SELECT Id, IsSyncing FROM Quote WHERE Id IN: quoteIdSet]){
                QuoteMap.put(quot.Id, quot.IsSyncing);
            }
            if(!productIdSet.isEmpty()){
                for(PriceBookEntry pbe:[SELECT Id, Product2Id, UnitPrice FROM PriceBookEntry WHERE Product2Id IN: productIdSet]){
                    listpriceMap.put(pbe.Product2Id, pbe.UnitPrice);
                }
                for(QuoteLineItem qtt: newqtlist){
                    if(QuoteMap.ContainsKey(qtt.QuoteId) && QuoteMap.get(qtt.QuoteId)==False){
                        if(listpriceMap.containsKey(qtt.Product2Id)){
                            if(qtt.UnitPrice!= null && qtt.Value_to_Calculate_Discount__c!= null){
                                qtt.Calculated_Discount__c=(1 - (qtt.Value_to_Calculate_Discount__c / qtt.UnitPrice )) * 100;
                                qtt.Discount = qtt.Calculated_Discount__c;
                            } if(qtt.UnitPrice!= null && qtt.Value_to_Calculate_Discount__c== null && qtt.Calculated_Discount__c!= null){
                                qtt.Discount = qtt.Calculated_Discount__c;
                            }
                            if(qtt.Quantity!= null){
                                qtt.Final_list_Price_Calculation__c= listpriceMap.get(qtt.Product2Id) * qtt.Quantity;
                                qtt.Final_Cost_Price_Calculation__c = qtt.Cost_Price_Calculation__c * qtt.Quantity;
                            }
                            if(qtt.Discount!= null){
                                qtt.Individual_Sales_Price_with_Discount__c= ((listpriceMap.get(qtt.Product2Id)-listpriceMap.get(qtt.Product2Id)*(qtt.Discount/100)));
                                qtt.Final_Price_Calculation__c= ((listpriceMap.get(qtt.Product2Id)-listpriceMap.get(qtt.Product2Id)*(qtt.Discount/100)))*qtt.Quantity;
                            }
                        } 
                    }
                }
            }
        }
    }
}