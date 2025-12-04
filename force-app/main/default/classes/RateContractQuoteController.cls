public class RateContractQuoteController {
    
    public Id recordId {get;set;}
    public String renderAs {get; set;}
    public static final string Dot_PDF='.pdf';
    public boolean showform{get;set;}
    public string Openpdf {get; set;}
    
    public string Street{get;set;}
    public string State{get;set;}
    public string Country{get;set;}
    public string PinCode{get;set;}
    public string GSTNO{get;set;}
    public string PanNo{get;set;}
    public string City{get;set;}
    public string CompanyName{get;set;}
    public string PhNo{get;set;}
    
    public Account objAccount {get;set;}
    public Partner__c objPartner {get;set;}
    public List<RateContract__c> productList {get; set;}
    public Boolean addOnProduct{get;set;}
    public string address {get;set;}
    public string quotename {get;set;}
    
    public RateContractQuoteController(){
        recordId = ApexPages.currentPage().getParameters().get('recordId');
        addOnProduct = Boolean.valueOf(ApexPages.currentPage().getParameters().get('AddonProduct'));
        String partnerPrefix = Partner__c.SObjectType.getDescribe().getKeyPrefix();
        String accPrefix = Account.SObjectType.getDescribe().getKeyPrefix();
        address = '';
        quotename ='';
        system.debug('--recordId--'+recordId);
        if(recordId !=NULL){
            
            if(string.valueof(recordId).startsWith(accPrefix) ){
                
                objAccount = [SELECT Id,Name,RecordType.Name,RCAutoNumber__c,BillingStreet,BillingCity,BillingState,BillingCountry,RateContractStartDate__c,RateContractEndDate__c,RC_Quote_No__c
                              FROM Account
                              WHERE Id =:recordId];
                
                address = objAccount.BillingStreet;
                address = address+','+objAccount.BillingCity;
                address = address+','+objAccount.BillingState;
                address = address+','+objAccount.BillingCountry;
                
                if(objAccount.BillingStreet !='' && objAccount.BillingStreet !=null){
                    address = objAccount.BillingStreet+',';
                }
                if(objAccount.BillingCity !='' && objAccount.BillingCity !=null){
                    address = address+objAccount.BillingCity+',';
                }
                if(objAccount.BillingState !='' && objAccount.BillingState !=null){
                    address = address+objAccount.BillingState+',';
                }
                if(objAccount.BillingCountry !='' && objAccount.BillingCountry !=null){
                    address = address+objAccount.BillingCountry;
                }
                
                productList = [SELECT Id,Name,Product__r.Name,ProductCode__c,Quantity__c,CustomerTransferPrice__c
                               FROM RateContract__c
                               WHERE Account__c =:recordId
                               AND AddOnProduct__c =:addOnProduct];
                
                Openpdf= 'Customer';
                quotename = 'Customer RC-'+objAccount.RCAutoNumber__c+'/ '+objAccount.Name;
                
            }else if(string.valueof(recordId).startsWith(partnerPrefix) ){
                system.debug('--partnerPrefix--'+partnerPrefix);
                objPartner = [SELECT Id,Name,Account__c,PartnerName__c,PartnerName__r.Name,Distributor__c,Distributor__r.Name,PartnerName__r.BillingStreet,PartnerName__r.BillingCity,PartnerName__r.BillingState,PartnerName__r.BillingCountry,
                              Distributor__r.BillingStreet,Distributor__r.BillingCity,Distributor__r.BillingState,Distributor__r.BillingCountry
                              FROM Partner__c
                              WHERE Id =:recordId];
                
                objAccount = [SELECT Id,Name,RecordType.Name,RCAutoNumber__c,BillingStreet,BillingCity,BillingState,BillingCountry,RateContractStartDate__c,RateContractEndDate__c,RC_Quote_No__c
                              FROM Account
                              WHERE Id =:objPartner.Account__c];
            
                productList = [SELECT Id,Name,Product__r.Name,ProductCode__c,Quantity__c,CustomerTransferPrice__c,DistributorTransferPrice__c,SITransferPrice__c
                               FROM RateContract__c
                               WHERE PartnerDistributor__c =:recordId
                               AND AddOnProduct__c =:addOnProduct];
                if(objPartner.PartnerName__c != null){
                    Openpdf = 'Partner';
                    
                    if(objPartner.PartnerName__r.BillingStreet !='' && objPartner.PartnerName__r.BillingStreet !=null){
                        address = objPartner.PartnerName__r.BillingStreet+',';
                    }
                    if(objPartner.PartnerName__r.BillingCity !='' && objPartner.PartnerName__r.BillingCity !=null){
                        address = address+objPartner.PartnerName__r.BillingCity+',';
                    }
                    if(objPartner.PartnerName__r.BillingState !='' && objPartner.PartnerName__r.BillingState !=null){
                        address = address+objPartner.PartnerName__r.BillingState+',';
                    }
                    if(objPartner.PartnerName__r.BillingCountry !='' && objPartner.PartnerName__r.BillingCountry !=null){
                        address = address+objPartner.PartnerName__r.BillingCountry;
                    }
                    
                    quotename = 'Partner RC-'+objAccount.RCAutoNumber__c+'/ '+objAccount.Name;
                    
                }else if(objPartner.Distributor__c != null){
                	Openpdf= 'Distributor';
                    
                    if(objPartner.Distributor__r.BillingStreet !='' && objPartner.Distributor__r.BillingStreet !=null){
                        address = objPartner.Distributor__r.BillingStreet+',';
                    }
                    if(objPartner.Distributor__r.BillingCity !='' && objPartner.Distributor__r.BillingCity !=null){
                        address = address+objPartner.Distributor__r.BillingCity+',';
                    }
                    if(objPartner.Distributor__r.BillingState !='' && objPartner.Distributor__r.BillingState !=null){
                        address = address+objPartner.Distributor__r.BillingState+',';
                    }
                    if(objPartner.Distributor__r.BillingCountry !='' && objPartner.Distributor__r.BillingCountry !=null){
                        address = address+objPartner.Distributor__r.BillingCountry;
                    }
                    
                    quotename = 'Distributor RC-'+objAccount.RCAutoNumber__c+'/ '+objAccount.Name;
                }
            }
            showform=false;
            
            Custom_Address__c cc= Custom_Address__c.getOrgDefaults();
            Street=cc.Street__c;
            State=cc.State__c;
            City =cc.City__c;
            GSTNO= cc.GST_No__c;
            PinCode=cc.PinCode__c;
            PanNo=cc.Pan_No__c;
            CompanyName=cc.Company_Name__c;
            PhNo=cc.Phone__c;
        }
    }
    public PageReference print() {
        renderAs = 'PDF';
        try{
            PageReference pdfPage = Page.RateContractQuote;
            Attachment attach = new Attachment();
            Blob pdfBlob;
            try {
                pdfBlob = pdfPage.getContentAsPDF();
            }catch (VisualforceException e) {
                pdfBlob = Blob.valueOf('Some Text');
            } 
            
            attach.parentId = recordId;
            if(addOnProduct == true){
                quotename = quotename+' AddonProducts';
            }else{
                
            }
            
            attach.Name = quotename + Dot_PDF;
            attach.body = pdfBlob;
            insert attach;
        }catch(Exception e){  
            
        }
        PageReference pageRef = new PageReference('/'+recordId);
        pageRef.setRedirect(true);
        return pageRef;  
    } 
    public PageReference cancel() {
        PageReference pageRef = new PageReference('/'+recordId);
        pageRef.setRedirect(true);
        return pageRef;  
    }
}