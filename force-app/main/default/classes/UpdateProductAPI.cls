@RestResource(urlMapping='/UpdateItem/*')
global class UpdateProductAPI {
	@HttpPost
    global static Response updateSAPItemCode()
    {
        Response objResp = new Response();
        String jsonReqMsg;
        RestRequest request = RestContext.request;
        jsonReqMsg = request.requestBody.toString().trim();
        Request objRequest = New Request();
        objRequest = (Request)JSON.deserializeStrict(jsonReqMsg,Request.class);
        try{
            if(objRequest.ItemCode !='')
            {
                List<Product2> productList = new List<Product2>();
                Product2 objProduct = [SELECT Id,SAPItemCode__c,SAPItemGroup__c
                                       FROM Product2
                                       WHERE Name =: objRequest.ItemName 
                                       AND ProductCode =: objRequest.ItemCode];
                
                objProduct.SAPItemCode__c = objRequest.SAPItemCode;
                objProduct.SAPItemGroup__c = objRequest.SAPItemGroup;
                productList.add(objProduct);
                
                if(!productList.isEmpty())
                {
                    Database.saveResult[] results =  Database.update(productList,false);
                    for(integer i=0; i<results.size(); i++ )
                    {
                        if(results[i].isSuccess())
                        {
                            objResp.SAPItemCode = productList[i].SAPItemCode__c;
                            objResp.message = 'Success';
                            
                        }else
                        {
                            Database.Error error = results.get(i).getErrors().get(0);
                            objResp.message = error.getMessage();
                        }
                    }
                }
            }
        }catch(exception e){
            objResp.message = e.getMessage();
        }
        return objResp;
    }
    global class Request
    {
        public string ItemName;
        public string ItemCode;
        public string ItemFamily;
        public string SAPItemCode;
        public string SAPItemGroup;
    }
    global class Response  
    {  
        public string message;
        public string SAPItemCode;
    }
}