@RestResource(urlMapping='/UpdateCustomer/*')
global without sharing class UpdateCustomerAPI {
	@HttpPost
    global static Response updateSAPCustomerId()
    {
        Response objResp = new Response();
        String jsonReqMsg;
        RestRequest request = RestContext.request;
        jsonReqMsg = request.requestBody.toString().trim();
        Request objRequest = New Request();
        objRequest = (Request)JSON.deserializeStrict(jsonReqMsg,Request.class);
        if(objRequest.Name !='')
        {
            List<Account> accountList = new List<Account>();
            Account objAccount = [SELECT Id,SAPCustomerId__c
                                  FROM Account
                                  WHERE Name =: objRequest.Name 
                                  AND Website =: objRequest.Website];
            
            objAccount.SAPCustomerId__c = objRequest.SAPCustomerId;
            accountList.add(objAccount);
            
            if(!accountList.isEmpty())
            {
                Database.saveResult[] results =  Database.update(accountList,false);
                for(integer i=0; i<results.size(); i++ )
                {
                    if(results[i].isSuccess())
                    {
                        objResp.SAPCustomerId = accountList[i].SAPCustomerId__c;
                        objResp.message = 'Success';
                        
                    }else
                    {
                        Database.Error error = results.get(i).getErrors().get(0);
                        objResp.message = error.getMessage();
                    }
                }
            }
        }
        return objResp;
    }
    global class Request
    {
        public string Name;
        public string SAPCustomerId;
        public string Website;
    }
    global class Response  
    {  
        public string message;
        public string SAPCustomerId;
    }
}