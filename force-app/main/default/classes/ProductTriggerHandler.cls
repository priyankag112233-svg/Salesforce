public class ProductTriggerHandler 
{
    public static void checkProductCode(List<Product2> listproducts,Boolean isupdate)
    {
        Set<String> setProductCodes = New Set<String>();
        for(Product2 objproduct : listproducts)
        {
            if(objproduct.ProductCode != '' && objproduct.ProductCode != null)
            {
                setProductCodes.add(objproduct.ProductCode);
            }
        }
        Map<String,Integer> mapProducts = New Map<String,Integer>();
        for(Product2 objPrd : [Select Id,ProductCode from Product2 where ProductCode =:setProductCodes])
        {
            if(mapProducts.containskey(objPrd.ProductCode))
            {
                mapProducts.put(objPrd.ProductCode,mapProducts.get(objPrd.ProductCode)+1);
            }else
            {
                mapProducts.put(objPrd.ProductCode,1);
            }
        }
        for(Product2 objproduct : listproducts)
        {
            if(objproduct.ProductCode != '' && objproduct.ProductCode != null && mapProducts.containskey(objproduct.ProductCode))
            {
                if((isupdate == true && mapProducts.get(objproduct.ProductCode) >1) || (isupdate == false && mapProducts.get(objproduct.ProductCode) >0))
                objproduct.ProductCode.adderror('This Product Code already exists');
            }
        }
    }
	public static void checkRateCard(List<Product2> listproducts,map<Id,Product2> mapproducts)
    {
        if (mapproducts == null || mapproducts.isEmpty())
        {
            for(Product2 objproduct : listproducts)
            {
                if(objproduct.IsActive == true)
                {
                    objproduct.IsActive.adderror('Please add the MSP for the product to activate');
                }
            }
        }else
        {
            Map<Id,PriceBookEntry> mapPBEntries = New Map<Id,PriceBookEntry>();
            for(PriceBookEntry objPBEntry : [SELECT Id,Product2Id FROM pricebookentry WHERE Product2Id =:mapproducts.keyset()])
            {
                mapPBEntries.put(objPBEntry.Product2Id,objPBEntry);
            }
            for(Product2 objproduct : listproducts)
            {
                if(!mapPBEntries.containskey(objproduct.Id) && objproduct.IsActive == true)
                {
                    objproduct.IsActive.adderror('Please add the MSP to activate the Product');
                }
            }
        }
    }
}