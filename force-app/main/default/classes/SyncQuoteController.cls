/*******************************************************************************************************
* 
* @ Name            :   SyncQuoteController
* @ Purpose         :   Controller for send Sales Quotation to SAP
* @ Author          :   Gutha Yashwanth
* @ Test Class Name :   
*
*   Date            |  Developer Name     |  Version      |  Changes
* ======================================================================================================
*   29-07-2024      |  yashwanth           |  1.0          |  Initial Version
*
*******************************************************************************************************/
public class SyncQuoteController {
    public class Request {
        @InvocableVariable(required=true)
        public Id quoteId;
        
        @InvocableVariable
        public Boolean preSaleOrder;
    }
	/**
    * @description: The method controls the flow to send the quote details to SAP
    * @param: quoteIds: list of quote ids
    */
	@InvocableMethod(callout=true) 
    Public Static List<String> sendSalesQuote(List<Request> requests)
    {
        string httpMethod;
        String quoteId;
        Boolean preSaleOrder;
        Order ord;
        for (Request req : requests) 
        {
            quoteId = req.quoteId;
            preSaleOrder = req.preSaleOrder;
        }
        List<String> message = new List<String>();
        Quote salesQuote = [
            SELECT 
            Id,QuoteNumber,End_User_Frieght__c,Distributor_Frieight__c,SI_Freight__c,Opportunity.StageName,Opportunity.PORecievedDate__c,Opportunity.PONumber__c, RecordType.Name,Account.Name, Account.SAPCustomerId__c,Partner_System_integratorss__c,Partner_System_integratorss__r.SAPCustomerId__c,OpportunityId,
            Partner_System_integratorss__r.Name,Partner_System_integratorss__r.BillingStreet,Partner_System_integratorss__r.billingstate,Partner_System_integratorss__r.billingcity,Partner_System_integratorss__r.billingCountry,Partner_System_integratorss__r.billingpostalcode,Distributor_Payment_Terms__c,End_User_Payment_Terms__c,Name_of_the_Distributor__c,Name_of_the_Distributor__r.Name,Name_of_the_Distributor__r.SAPCustomerId__c,
            SI_Payment_Terms__c, CurrencyIsoCode, Prepared_Date__c,
            ShipTo__r.Name,BillTo__r.Name,SAPDocEntry__c,SAPDocNum__c,Valid_Date__c,
            (
                SELECT 
                Product2.SAPItemCode__c, Quantity, UnitPrice, 
                Product2.ProductCode, Description, Description__c 
                FROM 
                QuoteLineItems
            )
            FROM Quote
            WHERE Id =:quoteId
            LIMIT 1
        ];
        
        if(salesQuote.Opportunity.StageName =='Closed Won')
        {
            ord = [SELECT Id,DocNum__c
                     FROM Order
                     WHERE OpportunityId =:salesQuote.OpportunityId
                     Order by CreatedDate Desc
                     LIMIT 1];
        }
        
        SAPCredentials__c objSAPCredentials = [
            SELECT 
            Id, CompanyDB__c, EndPoint__c, Password__c,
            SAPSeries__c, UserName__c
            FROM 
            SAPCredentials__c
            LIMIT 1
        ];
        
        integer count = 0;
        List<DocumentLine> lineItems = new List<DocumentLine>();
        for(QuoteLineItem objLineItem : salesQuote.QuoteLineItems)
        {
            DocumentLine objItem = new DocumentLine();
            objItem.LineNum = count;
            objItem.ItemCode = objLineItem.Product2.SAPItemCode__c;
            objItem.ItemDescription = objLineItem.Description__c;
            objItem.Quantity = objLineItem.Quantity;
            objItem.Price = objLineItem.UnitPrice;
            objItem.TaxCode = '';
            objItem.DiscountPercent = 0.0;
            lineItems.add(objItem);
            count = count+1;
        }
        QuoteRequest objReq = new QuoteRequest();
        objReq.DocType = 'dDocument_Items';
        objReq.DocDate = system.today();
        objReq.DocDueDate = salesQuote.Valid_Date__c;
        objReq.Series = integer.valueOf(objSAPCredentials.SAPSeries__c);
        objReq.DocRate = 1.0;
        if(salesQuote.RecordType.Name == 'End Customer'){
            objReq.Comments = salesQuote.End_User_Payment_Terms__c;
            objReq.CardCode = salesQuote.Account.SAPCustomerId__c;
            objReq.U_Frieght = salesQuote.End_User_Frieght__c;
        }else if(salesQuote.RecordType.Name == 'Distributor'){
            objReq.Comments = salesQuote.Distributor_Payment_Terms__c;
            objReq.CardCode = salesQuote.Name_of_the_Distributor__r.SAPCustomerId__c;
            objReq.U_Frieght = salesQuote.Distributor_Frieight__c;
        }else if(salesQuote.RecordType.Name == 'Quote Prepared for Partner'){
            objReq.Comments = salesQuote.SI_Payment_Terms__c;
            objReq.CardCode = salesQuote.Partner_System_integratorss__r.SAPCustomerId__c;
            objReq.U_Frieght = salesQuote.SI_Freight__c;
        }else{
            objReq.Comments = '';
        }
        objReq.TaxDate = salesQuote.Prepared_Date__c;
        objReq.ShipToCode = salesQuote.ShipTo__r.Name;
        objReq.PayToCode = salesQuote.BillTo__r.Name;
        objReq.U_Quoteno = string.valueOf(salesQuote.QuoteNumber);
        objReq.U_Endcustcode = salesQuote.Account.SAPCustomerId__c;
        objReq.U_Endcustomer = salesQuote.Account.Name;
        objReq.U_Partner = salesQuote.Partner_System_integratorss__r.SAPCustomerId__c;
        objReq.U_Partnername = salesQuote.Partner_System_integratorss__r.Name;
        objReq.U_Partneraddress = salesQuote.Partner_System_integratorss__r.billingstreet+' '+ salesQuote.Partner_System_integratorss__r.billingcity +' '+ salesQuote.Partner_System_integratorss__r.billingstate +' '+ salesQuote.Partner_System_integratorss__r.billingPostalCode+' '+ salesQuote.Partner_System_integratorss__r.BillingCountry;
        objReq.U_Podate = salesQuote.Opportunity.PORecievedDate__c;
        if(preSaleOrder == true)
        {
            objReq.U_PreSaleOrder = 'Y';
        }else{
            objReq.U_PreSaleOrder = 'N';
        }
        system.debug('---'+salesQuote.SAPDocNum__c);
        if(salesQuote.SAPDocNum__c !='' && salesQuote.SAPDocNum__c !=null)
        {
            objReq.U_SapDocNumber = salesQuote.SAPDocNum__c;
            httpMethod = 'PATCH';
        }else{
            httpMethod = 'POST';
        }
        if(salesQuote.SAPDocEntry__c !=null && salesQuote.SAPDocEntry__c !=''){
            objReq.DocEntry = integer.valueOf(salesQuote.SAPDocEntry__c);
        }
        objReq.NumAtCard = salesQuote.Opportunity.PONumber__c;
        objReq.WhsCode = 'DS01';
        objReq.DocumentLines = lineItems;
        
        string endpoint = label.SAPLoginAPI;
        string body = '{'+
            +'"CompanyDB":"' + objSAPCredentials.CompanyDB__c + '",'+
            +'"UserName":"' + objSAPCredentials.UserName__c + '",'+
            +'"Password":"' + objSAPCredentials.Password__c + '"'+
            +'}';
        
        HttpResponse objHttpResponse =  SendRequest(endpoint,'POST','',body,'');
        if (objHttpResponse.getStatusCode() == 201 || objHttpResponse.getStatusCode() == 200){
            String response = objHttpResponse.getBody();
            response = response.replace('odata.metadata', 'metadata');
            SAPAuthResponse resp = (SAPAuthResponse)JSON.deserialize(response, SAPAuthResponse.class);
            if(String.isNotBlank(resp.SessionId)){
                string quoteEndpoint = label.SAPQuoteAPI;
                if(salesQuote.SAPDocEntry__c !=null && salesQuote.SAPDocEntry__c !=''){
                    objReq.DocEntry = integer.valueOf(salesQuote.SAPDocEntry__c);
                    quoteEndpoint = quoteEndpoint+'('+salesQuote.SAPDocEntry__c+')';
                }
                String quoteBody = JSON.serialize(objReq);
                system.debug('--'+quoteBody);
                HttpResponse objHttpQuoteResponse = SendRequest(quoteEndpoint,httpMethod,resp.SessionId, quoteBody,'application/json');
                system.debug('--'+objHttpQuoteResponse.getBody());
                if (objHttpQuoteResponse.getStatusCode() == 200 || objHttpQuoteResponse.getStatusCode() == 201 || objHttpQuoteResponse.getStatusCode() == 204){
                    if(objHttpQuoteResponse.getBody() !='' && objHttpQuoteResponse.getBody() !=null)
                    {
                        String quoteResp = objHttpQuoteResponse.getBody();
                        quoteResp = quoteResp.replace('odata.metadata', 'metadata');
                        quoteResp = quoteResp.replace('odata.etag', 'etag');
                        quoteResp = quoteResp.replace('Currency', 'metadata');
                        system.debug('--quoteResp--'+quoteResp);
                        Map<String, Object> result = (Map<String, Object> ) System.JSON.deserializeUntyped(quoteResp);
                        if(result.keySet().contains('DocEntry')){
                            salesQuote.SAPDocEntry__c = String.valueOf(result.get('DocEntry'));
                        }
                        if(result.keySet().contains('DocNum')){
                            salesQuote.SAPDocNum__c = String.valueOf(result.get('DocNum'));
                            if(ord !=null)
                            {
                                ord.DocNum__c = String.valueOf(result.get('DocNum'));
                                update ord;
                            }
                        }
                        update salesQuote;
                    }
                    message.add('Success');
                    if(salesQuote.SAPDocNum__c != '' && salesQuote.SAPDocNum__c != null){
                        //message = sendQuoteAttachments(quoteIds,resp.SessionId,salesQuote.SAPDocNum__c);
                    }
                }else{
                    ErrorResponse errorResp = (ErrorResponse)JSON.deserialize(objHttpQuoteResponse.getBody(), ErrorResponse.class);
                    message.add(errorResp.error.message.value);
                }
            }
        }else{
            ErrorResponse errorResp = (ErrorResponse)JSON.deserialize(objHttpResponse.getBody(), ErrorResponse.class);
            message.add(errorResp.error.message.value);
        }
        return message;
    }
	/**
    * @description: The method to send the Quote Attachment to SAP
    * @param: quoteIds: list of quote ids
    * @param: strSessionId: SAP session Id
    * @param: sapDocNum: SAP Quote Doc no
    */
    /*Public Static List<String> sendQuoteAttachments(List<Id> quoteIds,String strSessionId,String sapDocNum)
    {
        List<String> message = new List<String>();
        
        Quote salesQuote = [SELECT Id, RecordType.Name, Account.SAPCustomerId__c,OpportunityId
                            FROM Quote
                            WHERE Id =:quoteIds
                            LIMIT 1
                           ];
        
		Attachment quoteAttachment = [SELECT Id,Name,Body
                                      FROM Attachment
                                      WHERE parentId =:quoteIds
                                      Order by CreatedDate Desc 
                                      LIMIT 1];  
        
        QuoteAttachment att = new QuoteAttachment();
        att.FileName = quoteAttachment.Name;
        att.FileContent = quoteAttachment.Body;
        att.ObjectType = '23';
        att.UserSign = 1;
        att.DocEntry = integer.valueOf(sapDocNum);
            
        String attachmentBody = JSON.serialize(att);
        
        HttpResponse objHttpAttachmentResponse = SendRequest(label.SAPAttachmentAPI,'POST',strSessionId, attachmentBody,'application/json');
        if (objHttpAttachmentResponse.getStatusCode() == 200 || objHttpAttachmentResponse.getStatusCode() == 201){
            message.add('Success');
        }else{
            ErrorResponse errorResp = (ErrorResponse)JSON.deserialize(objHttpAttachmentResponse.getBody(), ErrorResponse.class);
            message.add(errorResp.error.message.value);
        }
        return message;
    }*/
    /**
    * @description: The method to send the PO Attachment to SAP
    * @param: quoteIds: list of quote ids
    * @param: strSessionId: SAP session Id
    * @param: sapDocNum: SAP Quote Doc no
    */
    /*Public Static List<String> sendPOAttachments(List<Id> quoteIds,String strSessionId,String sapDocNum)
    {
        List<String> message = new List<String>();
        
        Quote salesQuote = [SELECT Id, RecordType.Name, Account.SAPCustomerId__c,OpportunityId
                            FROM Quote
                            WHERE Id =:quoteIds
                            LIMIT 1
                           ];
        
		Attachment poAttachment = [SELECT Id,Name,Body
                                      FROM Attachment
                                      WHERE parentId =:salesQuote.OpportunityId
                                      Order by CreatedDate Desc 
                                      LIMIT 1];  
        
        QuoteAttachment att = new QuoteAttachment();
        att.FileName = poAttachment.Name;
        att.FileContent = poAttachment.Body;
        att.ObjectType = '23';
        att.UserSign = 1;
        att.DocEntry = integer.valueOf(sapDocNum);
            
        String attachmentBody = JSON.serialize(att);
        
        HttpResponse objHttpAttachmentResponse = SendRequest(label.SAPAttachmentAPI,'POST',strSessionId, '','application/json');
        if (objHttpAttachmentResponse.getStatusCode() == 200 || objHttpAttachmentResponse.getStatusCode() == 201){
            message.add('Success');
        }else{
            ErrorResponse errorResp = (ErrorResponse)JSON.deserialize(objHttpAttachmentResponse.getBody(), ErrorResponse.class);
            message.add(errorResp.error.message.value);
        }
        return message;
    }*/
	/**
    * @description: This is a reusable method to call the SAP API
    * @param: strEndpoint: End point for the API
    * @param: strMethod: HTTP method for the API
    * @param: strSessionId: If session Id is being used we are sending the session id for authorization
    * @param: strBody: Body of the API
    * @param: strContentType: The content type header for the API
    */	
    public static HttpResponse SendRequest(String strEndpoint, String strMethod, String strSessionId, String strBody, String strContentType){
        String strResponse;
        HttpRequest objHttpRequest = new HttpRequest();
        objHttpRequest.setEndpoint(strEndpoint);
        objHttpRequest.setMethod(strMethod);
        objHttpRequest.setTimeout(119990);
        if(String.isNotBlank(strContentType)){
            objHttpRequest.setHeader('content-type', strContentType);
        }
        if(String.isNotBlank(strSessionId)){
            objHttpRequest.setHeader('cookie','B1SESSION='+strSessionId+'; ROUTEID=.node4');
        }
        objHttpRequest.setBody(strBody);
        Http objHttp = new Http();
        HttpResponse objHttpResponse = new HttpResponse();
        objHttpResponse = objHttp.send(objHttpRequest);
        return objHttpResponse;
    } 
	
    public class SAPAuthResponse{
        public string metadata;
        public string SessionId;
        public string Version;
        public string SessionTimeout;
    }
	public class ErrorResponse{
		public error error;
    }
    public class Message{
        public String value;
        public String lang;
    }
    public class error{
        public Message message;
        public Integer code;
    }
    public class QuoteRequest{
        public string DocType;
        public Date DocDate;
        public Date DocDueDate;
        public integer Series;
        public string CardCode;
        public decimal DocRate;
        public string Comments;
        public Date TaxDate;
        public string ShipToCode;
        public string PayToCode;
        public string U_Quoteno;
        public string U_Endcustcode;
        public string U_Endcustomer;
        public string U_Partner;
        public string U_Partnername;
        public string U_Partneraddress;
        public string U_PreSaleOrder;
        public string U_SapDocNumber;
        public Integer DocEntry;
        public Date U_Podate;
        public String U_Frieght;
        public string NumAtCard;
        public string WhsCode;
        public List<DocumentLine> DocumentLines;
    }
	
    public class DocumentLine{
        public integer LineNum;
        public string ItemCode;
        public string ItemDescription;
        public decimal Quantity;
        //public string WhsCode;
        public decimal Price;
        public string TaxCode;
        public decimal DiscountPercent;		
    }
    public class QuoteAttachment{
        public string FileName;
        public Blob FileContent;
        public string ObjectType;
        public integer UserSign;
        public integer DocEntry;
    }
}