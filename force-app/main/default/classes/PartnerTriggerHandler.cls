public class PartnerTriggerHandler 
{
    public static void checkContact(List<Partner__c> listPartners)
    {
        set<Id> setAccountIds = New Set<Id>();
        set<Id> setOppIds = New Set<Id>();
        set<Id> setPrimaryOppIds = New Set<Id>();
        for(Partner__c objPartner : listPartners)
        {
            if(objPartner.PartnerName__c != null)
            {
                setAccountIds.add(objPartner.PartnerName__c);
            }
            if(objPartner.Opportunity__c != null)
            {
                setOppIds.add(objPartner.Opportunity__c);
            }
            if(objPartner.Opportunity__c != null && objPartner.PrimaryPartner__c == true)
            {
                setPrimaryOppIds.add(objPartner.Opportunity__c);
            }
        }
        if(setAccountIds.size() > 0)
        {
            Map<Id,Integer> mapcontacts = New Map<Id,Integer>();
            Map<Id,Account> mapAccounts = New Map<Id,Account>();
            Map<Id,Opportunity> mapOpportunities = New Map<Id,Opportunity>();
            Map<Id,Integer> mapPrimaryPartners = New Map<Id,Integer>();
            set<Id> setAccids = New set<Id>();
            for(Opportunity objOpp : [SELECT id,Accountid,Opportunity_Type__c,(Select Id,Opportunity__c,PrimaryPartner__c From Partner__r where PrimaryPartner__c = true) From Opportunity where id =:setOppIds])
            {
                if(objOpp.AccountId != Null && objOpp.Opportunity_Type__c == 'Rate Contract')
                {
                    setAccids.add(objOpp.Accountid);
                    mapOpportunities.put(objOpp.Id,objOpp);
                }
                mapPrimaryPartners.put(objOpp.Id,objOpp.Partner__r.size());
            }
            Map<String,Partner__c> mapPartners = New Map<String,Partner__c>();
            For(Partner__c ObjPartner : [Select Id,Opportunity__c,Account__c,PartnerName__c From Partner__c where Account__c =:setAccids])
            {
                String opportunityPartner = ObjPartner.PartnerName__c+'-'+ObjPartner.Account__c;
                mapPartners.put(opportunityPartner,ObjPartner);
            }
            for(Account objacc : [Select Id,Recordtype.Name,(SELECT Id FROM Contacts) FROM Account WHERE Id In : setAccountIds])
            {
                mapAccounts.put(objacc.Id,objacc);
                if(objacc.contacts.size() > 0)
                {
                    mapcontacts.put(objacc.Id,objacc.contacts.size());
                }
            }
            for(Partner__c objPartner : listPartners)
            {
                if(!mapcontacts.containskey(objPartner.PartnerName__c) && objPartner.PartnerName__c != null && mapAccounts.containskey(objPartner.PartnerName__c) && mapAccounts.get(objPartner.PartnerName__c).Recordtype.Name !='Customer')
                {
                    objPartner.PartnerName__c.adderror('Atleast 1 contact is required under the selected Account Inorder to add Partner');
                }
                if(mapOpportunities.containskey(objPartner.Opportunity__c))
                {
                    String opportunityPartner = objPartner.PartnerName__c+'-'+mapOpportunities.get(objPartner.Opportunity__c).AccountId;
                    if(!mapPartners.containskey(opportunityPartner))
                    {
                        objPartner.adderror('Allowed to add only Rate Contract Partner');
                    }
                }
                if(objPartner.Opportunity__c != null && objPartner.PrimaryPartner__c == true && mapPrimaryPartners.containskey(objPartner.Opportunity__c) && mapPrimaryPartners.get(objPartner.Opportunity__c) > 0)
                {
                    objPartner.adderror('Only 1 Primary Partner can be added per Opportunity');
                }
            }
        }
    }
}