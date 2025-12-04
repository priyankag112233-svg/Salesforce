@RestResource(urlMapping='/UpdateAddress/*')
global class UpdateAddressAPI {
	@HttpPost
    global static Response updateAddress()
    {
        Response objResp = new Response();
        String jsonReqMsg;
        RestRequest request = RestContext.request;
        jsonReqMsg = request.requestBody.toString().trim();
        Request objRequest = New Request();
        objRequest = (Request)JSON.deserializeStrict(jsonReqMsg,Request.class);
        if(objRequest.SAPCustomerId !='')
        {
            List<Address__c> addressList = new List<Address__c>();
            Account objAccount;
            Address__c  Address;
            try{
                objAccount = [SELECT Id,SAPCustomerId__c
                              FROM Account
                              WHERE SAPCustomerId__c =: objRequest.SAPCustomerId
                              LIMIT 1];                
                
            }catch(exception e){
                objResp.AddressCode = objRequest.AddressId;
                objResp.message = 'SAP Customer Id not found.';
            }
            if(objAccount !=null){
                Address__c objAddress;
                try{
                    String addressType;
                    if(objRequest.AddressType == 'S'){
                        addressType = 'Ship To';
                    }else if(objRequest.AddressType == 'B'){
                        addressType = 'Bill To';
                    }
                    objAddress = [SELECT Id,Name,AddressType__c,Address__c,State__c,City__c,Country__c,Building__c,Block__c,PostalCode__c
                                  FROM Address__c
                                  WHERE Account__c =: objAccount.Id
                                  AND Name =: objRequest.AddressId
                                  AND AddressType__c =:addressType 
                                  LIMIT 1];
                    
                    objAddress.Name = objRequest.AddressId;
                    objAddress.Address__c = '';
                    if(objRequest.StreetNo !='' && objRequest.StreetNo !=null){
                        objAddress.Address__c = objRequest.StreetNo;
                    }
                    if(objRequest.StreetPOBox !='' && objRequest.StreetPOBox !=null){
                        objAddress.Address__c = objAddress.Address__c+' '+objRequest.StreetPOBox;
                    }
                    if(objRequest.AddressName2 !='' && objRequest.AddressName2 !=null){
                        objAddress.Address__c = objAddress.Address__c+' '+objRequest.AddressName2;
                    }
                    if(objRequest.AddressName3 !='' && objRequest.AddressName3 !=null){
                        objAddress.Address__c = objAddress.Address__c+' '+objRequest.AddressName3;
                    }
                    objAddress.State__c = objRequest.State;
                    objAddress.City__c = objRequest.City;
                    objAddress.Country__c = objRequest.Country;
                    objAddress.Building__c = objRequest.Building;
                    objAddress.Block__c = objRequest.Block;
                    objAddress.PostalCode__c = objRequest.Zipcode;
                    
                    addressList.add(objAddress);
                }catch(exception e){
                    objAddress = new Address__c();
                    
                    if(objRequest.AddressType == 'S'){
                        objAddress.AddressType__c = 'Ship To';
                    }else if(objRequest.AddressType == 'B'){
                        objAddress.AddressType__c = 'Bill To';
                    }
                    objAddress.Account__c = objAccount.Id;
                    objAddress.Name = objRequest.AddressId;
                    if(objRequest.StreetNo !='' && objRequest.StreetNo !=null){
                        objAddress.Address__c = objRequest.StreetNo;
                    }
                    if(objRequest.StreetPOBox !='' && objRequest.StreetPOBox !=null){
                        objAddress.Address__c = objAddress.Address__c+' '+objRequest.StreetPOBox;
                    }
                    if(objRequest.AddressName2 !='' && objRequest.AddressName2 !=null){
                        objAddress.Address__c = objAddress.Address__c+' '+objRequest.AddressName2;
                    }
                    if(objRequest.AddressName3 !='' && objRequest.AddressName3 !=null){
                        objAddress.Address__c = objAddress.Address__c+' '+objRequest.AddressName3;
                    }
                    objAddress.State__c = objRequest.State;
                    objAddress.City__c = objRequest.City;
                    objAddress.Country__c = objRequest.Country;
                    objAddress.Building__c = objRequest.Building;
                    objAddress.Block__c = objRequest.Block;
                    objAddress.PostalCode__c = objRequest.Zipcode;
                    
                    addressList.add(objAddress);
                }
                                
                if(!addressList.isEmpty())
                {
                    Database.UpsertResult[] results = Database.upsert(addressList);
                    for(integer i=0; i<results.size(); i++ )
                    {
                        if(results[i].isSuccess())
                        {
                            objResp.AddressCode = addressList[i].Name;
                            objResp.message = 'Success';
                            
                        }else
                        {
                            Database.Error error = results.get(i).getErrors().get(0);
                            objResp.AddressCode = addressList[i].Name;
                            objResp.message = error.getMessage();
                        }
                    }
                }
            }else{
                objResp.AddressCode = objRequest.AddressId;
                objResp.message = 'SAP Customer Id not found.';
            }            
        }
        return objResp;
    }
    global class Request
    {
        public string AddressType;
        public string SAPCustomerId;
        public String AddressId;
        public String AddressName2;
        public String AddressName3;
        public string StreetPOBox;
        public string StreetNo;
        public string Block;
        public string Building;
        public string City;
        public string State;
        public string Country;
        public string Zipcode;
    }
    global class Response  
    {  
        public string message;
        public string AddressCode;
    }
}