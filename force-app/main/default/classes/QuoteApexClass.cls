public class QuoteApexClass 
{
    public static Boolean isTriggerExecuted = true;
    public static void checkSI(List<Quote> listQuote)
    {
        set<Id> setOppIds = New set<Id>();
        for(Quote objQuote: listQuote)
        {
            if(objQuote.Partner_System_integratorss__c !=null)
            {
                setOppIds.add(objQuote.OpportunityId);
            }
        }
        if(setOppIds.size() > 0)
        {
            Map<String,String> mapPartners =New Map<String,String>();
            for(Partner__c objPartner : [SELECT id,PartnerName__c,Opportunity__c,Opportunity__r.Partner_Account__c,Opportunity__r.Partner_SI_Account_2__c,Opportunity__r.Partner_SI_Account_3__c,Opportunity__r.Partner_SI_Account_4__c
                                         FROM Partner__c 
                                         WHERE Opportunity__c =:setOppIds])
            {
                String name = objPartner.Opportunity__c+'-'+objPartner.PartnerName__c;
                mapPartners.put(name,objPartner.Opportunity__c);
            }
            for(Opportunity objopp : [SELECT Id,Partner_Account__c,Partner_SI_Account_2__c,Partner_SI_Account_3__c,Partner_SI_Account_4__c 
                                      FROM Opportunity 
                                      WHERE Id =:setOppIds])
            {
                if(objopp.Partner_Account__c !=null)
                {
                    String partner1 = objopp.Id+'-'+objopp.Partner_Account__c;
                    mapPartners.put(partner1,objopp.Id);
                }
                if(objopp.Partner_SI_Account_2__c !=null)
                {
                    String partner2 = objopp.Id+'-'+objopp.Partner_SI_Account_2__c;
                    mapPartners.put(partner2,objopp.Id);
                }
                if(objopp.Partner_SI_Account_3__c !=null)
                {
                    String partner3 = objopp.Id+'-'+objopp.Partner_SI_Account_3__c;
                    mapPartners.put(partner3,objopp.Id);
                }
                if(objopp.Partner_SI_Account_4__c !=null)
                {
                    String partner4 = objopp.Id+'-'+objopp.Partner_SI_Account_4__c;
                    mapPartners.put(partner4,objopp.Id);
                }
            }
            for(Quote objQuote: listQuote)
            {
                String name = objQuote.OpportunityId+'-'+objQuote.Partner_System_integratorss__c;
                if(!mapPartners.containskey(name) && objQuote.Partner_System_integratorss__c !=null)
                {
                    objQuote.adderror('System Integrator/Partner should be with in the Opportunity Partners/SI');
                }
            }
        }
        isTriggerExecuted = false;
    }
    public static void checkSpecialProducts(List<Quote> listQuote)
    {
        set<Id> setOppIds = New set<Id>();
        for(Quote objQuote: listQuote)
        {
            if(objQuote.OpportunityId !=null)
            {
                setOppIds.add(objQuote.OpportunityId);
            }
        }
        map<Id,OpportunityLineItem> mapOppItems = new map<Id,OpportunityLineItem>();
        for(OpportunityLineItem oppLineItem : [SELECT Id,OpportunityId,MOQ__c,MOQApproval__c,Quantity,ProductFamily__c
                                               FROM OpportunityLineItem
                                               WHERE OpportunityId =:setOppIds
                                               AND MOQApproval__c !='Approved' 
                                               AND MOQApprovalRequired__c = true
                                               AND (ProductFamily__c ='Special product' Or ProductFamily__c ='Non-Standard')])
        {
            if(oppLineItem.MOQApproval__c !='Approved')
            {
                mapOppItems.put(oppLineItem.OpportunityId,oppLineItem);
            }
        }
        for(Quote objQuote: listQuote)
        {
            if(objQuote.OpportunityId !=null && mapOppItems.containsKey(objQuote.OpportunityId))
            {
                objQuote.adderror(mapOppItems.get(objQuote.OpportunityId).ProductFamily__c+' quantity should be greater than or equal to Product MOQ.');
            }
        }
    }
}