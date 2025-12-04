public class ExportQuoteasCSV 
{
    @AuraEnabled(Cacheable = true)
	public static string getQuote(String recordId)
    {
        List<Wrapperlineitem> listWrapperitems = New List<Wrapperlineitem>();
        Quote objQuote = [SELECT Id,Prepared_By__c,Opportunity.Name,Account.Name,Distributor_Partner_Name__r.Name,Name_of_the_Distributor__r.Name,Distributor_Payment_Terms__c,
                          Freight_value__c,Bill_To_Distributor_Address__c,Ship_To_text__c,
                          BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,
                          ShippingStreet,ShippingCity,ShippingState,ShippingCountry,ShippingPostalCode,
                          (SELECT Id,Product2.Name,Product2.Productcode,Quantity,UnitPrice FROM QuoteLineitems)
                          FROM Quote 
                          WHERE Id =: recordId];
        integer count = 0;
        string jSonRequest;
        for(QuoteLineItem objLineitem : objQuote.QuoteLineitems)
        {
            JSONGenerator genJson = JSON.createGenerator(true);
            genJson.writeStartObject();
            count = count+1;
            genJson.writeNumberField('Sl No', count);
            if(!string.isBlank(objQuote.Account.Name)) { genJson.writeStringField('Customer Name', objQuote.Account.Name); } else { genJson.writeStringField('Customer Name', '');}
            if(!string.isBlank(objQuote.Prepared_By__c)) { genJson.writeStringField('Sales Employee Name', objQuote.Prepared_By__c); } else { genJson.writeStringField('Sales_Employee_Name', '');}
            if(!string.isBlank(objQuote.Distributor_Partner_Name__r.Name)) { genJson.writeStringField('Partner Name', objQuote.Distributor_Partner_Name__r.Name); } else { genJson.writeStringField('Partner Name', '');}
            if(!string.isBlank(objQuote.Account.Name)) { genJson.writeStringField('End Customer Name', objQuote.Account.Name); } else { genJson.writeStringField('End_Customer_Name', '');}
            if(!string.isBlank(objLineitem.Product2.Productcode)) { genJson.writeStringField('Item No', objLineitem.Product2.Productcode); } else { genJson.writeStringField('Item No', '');}
            if(!string.isBlank(objLineitem.Product2.Name)) { genJson.writeStringField('Item Description', objLineitem.Product2.Name); } else { genJson.writeStringField('Item Description', '');}
            if(objLineitem.Quantity != null) { genJson.writeNumberField('Quantity', objLineitem.Quantity); } else { genJson.writeNumberField('Quantity', 0);}
            if(objLineitem.UnitPrice != null) { genJson.writeNumberField('Unit Price', objLineitem.UnitPrice); } else { genJson.writeNumberField('Unit Price', 0);}
            if(objQuote.Freight_value__c != null) { genJson.writeNumberField('Freight', objQuote.Freight_value__c); } else { genJson.writeNumberField('Freight', 0);}
            if(!string.isBlank(objQuote.Distributor_Payment_Terms__c)) { genJson.writeStringField('Payment Terms', objQuote.Distributor_Payment_Terms__c); } else { genJson.writeStringField('Payment Terms', '');}
            string shippingadd;
            if(!string.isBlank(objQuote.ShippingStreet)) { 
            	shippingadd = objQuote.ShippingStreet;
            }
            if(!string.isBlank(objQuote.ShippingCity)) { 
            	shippingadd = shippingadd+', '+objQuote.ShippingCity;
            }
            if(!string.isBlank(objQuote.ShippingState)) { 
            	shippingadd = shippingadd+', '+objQuote.ShippingState;
            }
            if(!string.isBlank(objQuote.ShippingCountry)) { 
            	shippingadd = shippingadd+', '+objQuote.ShippingCountry;
            }
            if(!string.isBlank(objQuote.ShippingPostalCode)) { 
            	shippingadd = shippingadd+', '+objQuote.ShippingPostalCode;
            }
            if(!string.isBlank(shippingadd)) { genJson.writeStringField('Shipping address', shippingadd); } else { genJson.writeStringField('Shipping address', '');}
            string billingadd;
            if(!string.isBlank(objQuote.BillingStreet)) { 
            	billingadd = objQuote.BillingStreet;
            }
            if(!string.isBlank(objQuote.BillingCity)) { 
            	billingadd = billingadd+', '+objQuote.BillingCity;
            }
            if(!string.isBlank(objQuote.BillingState)) { 
            	billingadd = billingadd+', '+objQuote.BillingState;
            }
            if(!string.isBlank(objQuote.BillingCountry)) { 
            	billingadd = billingadd+', '+objQuote.BillingCountry;
            }
            if(!string.isBlank(objQuote.BillingPostalCode)) { 
            	billingadd = billingadd+', '+objQuote.BillingPostalCode;
            }
            if(!string.isBlank(billingadd)) { genJson.writeStringField('Billing address', billingadd); } else { genJson.writeStringField('Billing address', '');}
                  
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
    public class Wrapperlineitem
    {
        @AuraEnabled public integer Sl_No;
        @AuraEnabled public string Customer_Name;
        @AuraEnabled public string Sales_Employee_Name;
        @AuraEnabled public string Zone;
        @AuraEnabled public string Partner_Name;
        @AuraEnabled public string End_Customer_Name;
        @AuraEnabled public string PO_No;
        @AuraEnabled public date PO_Date;
        @AuraEnabled public string Item_No;
        @AuraEnabled public string Item_Description;
        @AuraEnabled public decimal Quantity;
        @AuraEnabled public decimal Unit_Price;
        @AuraEnabled public string Tax_Code;
        @AuraEnabled public date Delivery_Date;
        @AuraEnabled public string Freight;
        @AuraEnabled public integer Payment_Terms;
        @AuraEnabled public string Shipping_address;
        @AuraEnabled public string Billing_address;
    }
}