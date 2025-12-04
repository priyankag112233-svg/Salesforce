@RestResource(urlMapping='/Customers/*')
global class CustomerAPI {
	@HttpGet
    global static Response getCustomers()
    {
        RestRequest request = RestContext.request;
        String jsonReqMsg = request.requestBody.toString().trim();
        Request objRequest = New Request();
        objRequest = (Request)JSON.deserializeStrict(jsonReqMsg,Request.class);
        Response ObjResponse = new Response();
        list<CustomerDetails> customerList = new list<CustomerDetails>();
        if(objRequest.FromDate !=null && objRequest.ToDate !=null)
        {
            List<Account> accountList = getCustomerAccounts(objRequest.FromDate,objRequest.ToDate);
            accountList.addall(getPartnerAccounts(objRequest.FromDate,objRequest.ToDate));
            accountList.addall(getDistributorAccounts(objRequest.FromDate,objRequest.ToDate));
            accountList.addall(getConsultantAccounts(objRequest.FromDate,objRequest.ToDate));
            for(Account objAccount : accountList)
            {
                if(objAccount.Id !=null)
                {
                    CustomerDetails objCustomer = new CustomerDetails();
                    objCustomer.Name = objAccount.Name;
                    objCustomer.CustomerType = objAccount.RecordType.Name;
                    if(objAccount.IsPartner__c == true)
                    {
                        objCustomer.CustomerType = objCustomer.CustomerType+'/ Partner';
                    }
                    objCustomer.Website = objAccount.Website;
                    objCustomer.CreatedDate = objAccount.CreatedDate.date();
                    objCustomer.ParentCustomer = objAccount.Parent.Name;
                    objCustomer.SAPParentCustomerId = objAccount.Parent.SAPCustomerId__c;
                    objCustomer.BillingStreet = objAccount.BillingStreet;
                    objCustomer.BillingCity = objAccount.BillingCity;
                    objCustomer.BillingState = objAccount.BillingState;
                    objCustomer.BillingCountry = objAccount.BillingCountry;
                    objCustomer.BillingPostalCode = objAccount.BillingPostalCode;
                    
                    customerList.add(objCustomer);
                }
            }
        }
        ObjResponse.data = customerList;
        return ObjResponse;
    }
    global static List<Account> getCustomerAccounts(Date FromDate,date ToDate)
    {
        return [SELECT Id,Name,RecordType.Name,IsPartner__c,Website,Parent.Name,Parent.SAPCustomerId__c,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,CreatedDate
                FROM Account 
                WHERE Id IN (SELECT AccountId FROM Opportunity WHERE (StageName='Closed Won' or StageName ='Negotiation/Review') and AccountId !='')
                AND SAPCustomerId__c = ''
                AND BillingState !='' 
                AND BillingCountry !='' 
                AND DAY_ONLY(CreatedDate) >= :FromDate 
                AND DAY_ONLY(CreatedDate) <= :ToDate];
    }
    global static List<Account> getPartnerAccounts(Date FromDate,date ToDate)
    {
        return [SELECT Id,Name,RecordType.Name,IsPartner__c,Website,Parent.Name,Parent.SAPCustomerId__c,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,CreatedDate
                FROM Account 
                WHERE SAPCustomerId__c = ''
                AND Id IN (SELECT PartnerName__c FROM Partner__c WHERE (Opportunity__r.StageName='Closed Won' or Opportunity__r.StageName='Negotiation/Review') and PartnerName__c !='')
                AND BillingState !='' 
                AND BillingCountry !='' 
                AND DAY_ONLY(CreatedDate) >= :FromDate 
                AND DAY_ONLY(CreatedDate) <= :ToDate];
    }
    global static List<Account> getDistributorAccounts(Date FromDate,date ToDate)
    {
        return [SELECT Id,Name,RecordType.Name,IsPartner__c,Website,Parent.Name,Parent.SAPCustomerId__c,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,CreatedDate
                FROM Account 
                WHERE SAPCustomerId__c = ''
                AND Id IN (SELECT Distributor_Accounts__c FROM Opportunity WHERE (StageName='Closed Won' or StageName ='Negotiation/Review') and Distributor_Accounts__c !='')
                AND BillingState !='' 
                AND BillingCountry !='' 
                AND DAY_ONLY(CreatedDate) >= :FromDate 
                AND DAY_ONLY(CreatedDate) <= :ToDate];
    }
    global static List<Account> getConsultantAccounts(Date FromDate,date ToDate)
    {
        return [SELECT Id,Name,RecordType.Name,IsPartner__c,Website,Parent.Name,Parent.SAPCustomerId__c,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,CreatedDate
                FROM Account 
                WHERE SAPCustomerId__c = ''
                AND Id IN (SELECT Architect_Builder_Consultant_Account__c FROM Opportunity WHERE (StageName='Closed Won' or StageName='Negotiation/Review') and Architect_Builder_Consultant_Account__c !='')
                AND BillingState !='' 
                AND BillingCountry !='' 
                AND DAY_ONLY(CreatedDate) >= :FromDate 
                AND DAY_ONLY(CreatedDate) <= :ToDate];
    }
    global class Response
    {
        global list<CustomerDetails> data;
    }
    global class CustomerDetails  
    {  
        public string Name;
        public string CustomerType;
        public string ParentCustomer;
        public string SAPParentCustomerId;
        public string Website;
        public Date CreatedDate;
        public string BillingStreet;
        public string BillingCity;
        public string BillingState;
        public string BillingCountry;
        public string BillingPostalCode;
    }
    global class Request
    {
        public Date FromDate;
        public Date ToDate;
    }
}