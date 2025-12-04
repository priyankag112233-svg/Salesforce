public class OpportunityTriggerHandler 
{
    public static void checkDocumentType(List<Opportunity> listOpportunities)
    {
        set<Id> setOppIds = New Set<Id>();
        for(Opportunity objOpp : listOpportunities)
        {
            if(objOpp.Document_Type__c != '' && objOpp.Document_Type__c !=null)
            {
                setOppIds.add(objOpp.Id);
            }
        }
        if(!setOppIds.isempty())
        {
            Map<Id,Partner__c> mapPartners = New Map<Id,Partner__c>();
            map<Id,Partner__c> mapAccounts = New Map<Id,Partner__c>();
            set<Id> setAccountIds = New Set<Id>();
            for(Partner__c objPartner : [SELECT id,PartnerName__c,Opportunity__c,PartnerName__r.billingstreet,PartnerName__r.billingcity,PartnerName__r.billingstate,PartnerName__r.billingcountry
                                         FROM Partner__c WHERE Opportunity__c =:setOppIds])
            {
                mapPartners.put(objPartner.Opportunity__c,objPartner);
                if(objPartner.PartnerName__r.billingstreet =='' && objPartner.PartnerName__r.BillingCity =='' && objPartner.PartnerName__r.BillingState =='' && objPartner.PartnerName__r.BillingCountry =='')
                {
                    mapAccounts.put(objPartner.Opportunity__c,objPartner);
                }
            }
            for(Opportunity objOpp : listOpportunities)
            {
                if(!mapPartners.containskey(objOpp.Id) && objOpp.Document_Type__c != '')
                {
                    objOpp.Document_Type__c.adderror('Please add atleast 1 Partner.');
                }else if(mapAccounts.containskey(objOpp.Id) && objOpp.Document_Type__c != '')
                {
                    objOpp.adderror('Please update Partner Address.');
                }
            }
        }
    }
    public static void checkTenderId(List<Opportunity> listOpportunities,Boolean isUpdate)
    {
        set<String> setTenderIds = New Set<String>();
        for(Opportunity objOpp : listOpportunities)
        {
            if(objOpp.Tender_Id__c != null)
            {
                setTenderIds.add(objOpp.Tender_Id__c);
            }
        }
        if(!setTenderIds.isempty())
        {
            Map<String,Integer> mapTenders = New Map<String,Integer>();
            for(Opportunity Objopp : [SELECT Id,Tender_Id__c FROM Opportunity WHERE Tender_Id__c =:setTenderIds])
            {
                if(mapTenders.containskey(objOpp.Tender_Id__c))
                {
                    mapTenders.put(Objopp.Tender_Id__c,mapTenders.get(objOpp.Tender_Id__c)+1);
                }else
                {
                    mapTenders.put(Objopp.Tender_Id__c,1);
                }
            }
            for(Opportunity objOpp : listOpportunities)
            {
                if(mapTenders.containskey(objOpp.Tender_Id__c) && ((objOpp.Tender_Id__c != null && isUpdate == false) || (isUpdate == true && mapTenders.get(objOpp.Tender_Id__c) >1)))
                {
                    objOpp.Tender_Id__c.adderror('Tender Id already exists');
                }
            }
        }
    }
    public static void checkContact(List<Opportunity> listOpportunities)
    {
        set<Id> setAccountIds = New Set<Id>();
        for(Opportunity objOpp : listOpportunities)
        {
            if(objOpp.AccountId != null)
            {
                setAccountIds.add(objOpp.AccountId);
            }
            if(objOpp.BuilderAccount__c != null)
            {
                setAccountIds.add(objOpp.BuilderAccount__c);
            }
            if(objOpp.Architect_Builder_Consultant_Account__c != null)
            {
                setAccountIds.add(objOpp.Architect_Builder_Consultant_Account__c);
            }
            if(objOpp.Distributor_Accounts__c != null)
            {
                setAccountIds.add(objOpp.Distributor_Accounts__c);
            }
            if(objOpp.DistributorPartnerAccount__c != null)
            {
                setAccountIds.add(objOpp.DistributorPartnerAccount__c);
            }
            if(objOpp.Partner_End_Customer_Account__c != null)
            {
                setAccountIds.add(objOpp.Partner_End_Customer_Account__c);
            }
        }
        if(setAccountIds.size() > 0)
        {
            Map<Id,Integer> mapcontacts = New Map<Id,Integer>();
            Map<Id,Account> mapAccounts = New Map<Id,Account>();
            for(Account objacc : [Select Id,Recordtype.Name,(SELECT Id FROM Contacts) FROM Account WHERE Id In : setAccountIds])
            {
                mapAccounts.put(objacc.Id,objacc);
                if(objacc.contacts.size() > 0)
                {
                    mapcontacts.put(objacc.Id,objacc.contacts.size());
                }
            }
            for(Opportunity objOpp : listOpportunities)
            {
                if(!mapcontacts.containskey(objOpp.AccountId) && objOpp.AccountId != null && mapAccounts.containskey(objOpp.AccountId) && mapAccounts.get(objOpp.AccountId).Recordtype.Name !='Customer')
                {
                    objOpp.AccountId.adderror('Atleast 1 contact is required under the selected Account Inorder to create Opportunity');
                }
                if(!mapcontacts.containskey(objOpp.BuilderAccount__c) && objOpp.BuilderAccount__c != null && mapAccounts.containskey(objOpp.BuilderAccount__c) && mapAccounts.get(objOpp.BuilderAccount__c).Recordtype.Name !='Customer')
                {
                    objOpp.BuilderAccount__c.adderror('Atleast 1 contact is required under the selected Account Inorder to create Opportunity');
                }
                if(!mapcontacts.containskey(objOpp.Architect_Builder_Consultant_Account__c) && objOpp.Architect_Builder_Consultant_Account__c != null && mapAccounts.containskey(objOpp.Architect_Builder_Consultant_Account__c) && mapAccounts.get(objOpp.Architect_Builder_Consultant_Account__c).Recordtype.Name !='Customer')
                {
                    objOpp.Architect_Builder_Consultant_Account__c.adderror('Atleast 1 contact is required under the selected Account Inorder to create Opportunity');
                }
                if(!mapcontacts.containskey(objOpp.Distributor_Accounts__c) && objOpp.Distributor_Accounts__c != null && mapAccounts.containskey(objOpp.Distributor_Accounts__c) && mapAccounts.get(objOpp.Distributor_Accounts__c).Recordtype.Name !='Customer')
                {
                    objOpp.Distributor_Accounts__c.adderror('Atleast 1 contact is required under the selected Account Inorder to create Opportunity');
                }
                if(!mapcontacts.containskey(objOpp.DistributorPartnerAccount__c) && objOpp.DistributorPartnerAccount__c != null && mapAccounts.containskey(objOpp.DistributorPartnerAccount__c) && mapAccounts.get(objOpp.DistributorPartnerAccount__c).Recordtype.Name !='Customer')
                {
                    objOpp.DistributorPartnerAccount__c.adderror('Atleast 1 contact is required under the selected Account Inorder to create Opportunity');
                }
                if(!mapcontacts.containskey(objOpp.Partner_End_Customer_Account__c) && objOpp.Partner_End_Customer_Account__c != null && mapAccounts.containskey(objOpp.Partner_End_Customer_Account__c) && mapAccounts.get(objOpp.Partner_End_Customer_Account__c).Recordtype.Name !='Customer')
                {
                    objOpp.Partner_End_Customer_Account__c.adderror('Atleast 1 contact is required under the selected Account Inorder to create Opportunity');
                }
            }
        }
    }
    public static void checkPOFiles(List<Opportunity> listOpportunities,Map<Id,Opportunity> oldMap)
    {
        set<Id> setoppids = New set<Id>();
        set<Id> setSIoppids = New set<Id>();
        for(Opportunity objopp : listOpportunities)
        {
            if(objopp.stagename == 'Closed Won' && objopp.stagename != oldMap.get(objopp.id).stagename && (objopp.DistributorStock__c ==null || objopp.DistributorStock__c == 'Partial Order'))
            {
                setoppids.add(objopp.id);
            }
            if(objopp.stagename == 'Closed Won' && objopp.stagename != oldMap.get(objopp.id).stagename)
            {
                setSIoppids.add(objopp.id);
            }
        }
        map<Id,ContentDocumentLink> mapFiles = New Map<Id,ContentDocumentLink>();
        map<Id,ContentVersion> mapPOFiles = New Map<Id,ContentVersion>();
        map<Id,Partner__c> mapPartners = New Map<Id,Partner__c>();
        map<Id,Integer> mapcountPartners = New Map<Id,Integer>();
        map<Id,Partner__c> mapPrimaryPartners = New Map<Id,Partner__c>();
        if(setSIoppids.size() > 0)
        {
            for(Partner__c objPartner : [SELECT Id,PrimaryPartner__c,Opportunity__c 
                                         FROM Partner__c 
                                         WHERE Opportunity__c =:setSIoppids])
            {
                mapPartners.put(objPartner.Opportunity__c,objPartner);
                if(!mapcountPartners.containskey(objPartner.Opportunity__c))
                {
                    mapcountPartners.put(objPartner.Opportunity__c,1);
                }else
                {
					mapcountPartners.put(objPartner.Opportunity__c,mapcountPartners.get(objPartner.Opportunity__c)+1);                    
                }
                if(objPartner.PrimaryPartner__c == true)
                {
                    mapPrimaryPartners.put(objPartner.Opportunity__c,objPartner);
                }
            }
        }
        if(setoppids.size() > 0)
        {
            set<Id> contentDocumentIds = new set<Id>();
            for(ContentDocumentLink objConLink : [SELECT Id,ContentDocumentId,LinkedEntityId from ContentDocumentLink WHERE LinkedEntityId =:setoppids])
            {
                if(objConLink.LinkedEntityId !=null && String.valueOf(objConLink.LinkedEntityId).startsWith('006'))
                {
                    mapFiles.put(objConLink.LinkedEntityId,objConLink);
                    contentDocumentIds.add(objConLink.ContentDocumentId);
                }
            }
            system.debug('--contentDocumentIds--'+contentDocumentIds);
            if(!contentDocumentIds.isEmpty())
            {
                for(ContentVersion objConver : [SELECT Id,ContentDocumentId,FileType__c from ContentVersion WHERE ContentDocumentId =:contentDocumentIds])
                {
                    if(objConver.ContentDocumentId !=null && objConver.FileType__c == 'PO')
                    {
                        mapPOFiles.put(objConver.ContentDocumentId,objConver);
                    }
                }
            }
        }
        List<Partner__c> listPartners = New List<Partner__c>();
        for(Opportunity objopp : listOpportunities)
        {
            system.debug('--mapPOFiles--'+mapPOFiles);
            if(!mapFiles.containskey(objopp.id) && setoppids.size() > 0 && (objopp.DistributorStock__c ==null || objopp.DistributorStock__c == 'Partial Order'))
            {
                objopp.adderror('Please upload PO to close the opportunity');
            }else if(mapFiles.containskey(objopp.id))
            {
                if(!mapPOFiles.containskey(mapFiles.get(objopp.id).ContentDocumentId))
                objopp.adderror('Please upload PO to close the opportunity');
            }
            if(!mapPrimaryPartners.containskey(objopp.id) && mapPartners.containskey(objopp.id) && mapcountPartners.containskey(objopp.id) && mapcountPartners.get(objopp.id) == 1)
            {
                Partner__c objPartner = mapPartners.get(objopp.id);
                objPartner.PrimaryPartner__c = true;
                listPartners.add(objPartner);
            }else if(!mapPrimaryPartners.containskey(objopp.id) && mapPartners.containskey(objopp.id))
            {
                objopp.adderror('Please Update Primary Partner to close the opportunity');
            }
        }
        if(!listPartners.isempty())
        {
            update listPartners;
        }
    }
}