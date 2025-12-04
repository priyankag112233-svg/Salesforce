public class OpportunityProductTriggerHandler 
{
    Public static Boolean stopRecurssion = true;
    public static void checkSpecialProduct(List<OpportunityLineItem> listOppItems)
    {
        Set<Id> productIds = New Set<Id>();
        Set<Id> opportunityIds = New Set<Id>();
        for(OpportunityLineItem objOppItem : listOppItems)
        {
            if(objOppItem.Product2Id !=null)
            {
                productIds.add(objOppItem.Product2Id);
            }
            if(objOppItem.OpportunityId !=null)
            {
                opportunityIds.add(objOppItem.OpportunityId);
            }
        }
        Map<Id,Opportunity> mapOpportunities = New Map<Id,Opportunity>([SELECT Id,AccountId FROM Opportunity WHERE Id =:opportunityIds]);
        if(!productIds.isempty())
        {
            Map<Id,Product2> mapProducts = New Map<Id,Product2>([SELECT Id,Family,Account__c,Account1__c,Account2__c,Account3__c,Account4__c,Opportunity__c,Opportunity1__c,Opportunity2__c,Opportunity3__c,Opportunity4__c 
                                                                 FROM Product2 
                                                                 WHERE Id=:productIds AND Family='Special Product']);
            for(OpportunityLineItem objOppItem : listOppItems)
            {
                if(objOppItem.Product2Id !=null && objOppItem.OpportunityId !=null && mapOpportunities.containskey(objOppItem.OpportunityId) && mapProducts.containskey(objOppItem.Product2Id))
                {
                    if(objOppItem.OpportunityId != mapProducts.get(objOppItem.Product2Id).Opportunity__c && objOppItem.OpportunityId != mapProducts.get(objOppItem.Product2Id).Opportunity1__c && objOppItem.OpportunityId != mapProducts.get(objOppItem.Product2Id).Opportunity2__c &&
                       objOppItem.OpportunityId != mapProducts.get(objOppItem.Product2Id).Opportunity3__c && objOppItem.OpportunityId != mapProducts.get(objOppItem.Product2Id).Opportunity4__c && mapOpportunities.get(objOppItem.OpportunityId).AccountId != mapProducts.get(objOppItem.Product2Id).Account__c &&
                       mapOpportunities.get(objOppItem.OpportunityId).AccountId != mapProducts.get(objOppItem.Product2Id).Account1__c && mapOpportunities.get(objOppItem.OpportunityId).AccountId != mapProducts.get(objOppItem.Product2Id).Account2__c &&
                       mapOpportunities.get(objOppItem.OpportunityId).AccountId != mapProducts.get(objOppItem.Product2Id).Account3__c && mapOpportunities.get(objOppItem.OpportunityId).AccountId != mapProducts.get(objOppItem.Product2Id).Account4__c)
                    {
                        objOppItem.adderror('Please Contact Admin to add Special Product');
                    }
                }
            }
        }
    }
    public static void updateMargins(List<OpportunityLineItem> listOppItems)
    {
        Set<Id> oppIds = New Set<Id>();
        for(OpportunityLineItem objOppItem : listOppItems)
        {
            oppIds.add(objOppItem.OpportunityId);
        }
        Map<Id,Opportunity> mapOpportunities = New Map<Id,Opportunity>();
        Map<Id,Decimal> mapMSPItems = New Map<Id,Decimal>();
        Map<Id,Decimal> mapGrossItems = New Map<Id,Decimal>();
        for(OpportunityLineItem objOppItem : [SELECT Id,TotalPrice,Quantity,ListPrice,OpportunityId,MSPMargin__c,SpecialMargin__c,GrossMargin__c 
                                              FROM OpportunityLineItem 
                                              WHERE OpportunityId=:oppIds
                                              AND ProductCode !='FR01'])
        {
            if(!mapMSPItems.containskey(objOppItem.OpportunityId))
            {
                mapMSPItems.put(objOppItem.OpportunityId,objOppItem.Quantity*objOppItem.ListPrice);
            }else
            {
                mapMSPItems.put(objOppItem.OpportunityId,mapMSPItems.get(objOppItem.OpportunityId)+(objOppItem.Quantity*objOppItem.ListPrice));
            }
            if(!mapGrossItems.containskey(objOppItem.OpportunityId))
            {
                mapGrossItems.put(objOppItem.OpportunityId,objOppItem.TotalPrice);
            }else
            {
                mapGrossItems.put(objOppItem.OpportunityId,mapGrossItems.get(objOppItem.OpportunityId)+(objOppItem.TotalPrice));
            }
            if(mapOpportunities.containskey(objOppItem.OpportunityId))
            {
                Opportunity opp = New Opportunity();
                opp.Id = objOppItem.OpportunityId;
                opp.MSPMargin__c = mapOpportunities.get(objOppItem.OpportunityId).MSPMargin__c+((objOppItem.MSPMargin__c*objOppItem.Quantity*objOppItem.ListPrice)/100);
                if(objOppItem.TotalPrice !=null && objOppItem.GrossMargin__c !=null)
                {
                    opp.GrossMargin__c = mapOpportunities.get(objOppItem.OpportunityId).GrossMargin__c+((objOppItem.GrossMargin__c*objOppItem.TotalPrice)/100);
                }else{
                    opp.GrossMargin__c = mapOpportunities.get(objOppItem.OpportunityId).GrossMargin__c;
                }
                if(objOppItem.TotalPrice !=null && objOppItem.SpecialMargin__c !=null)
                {
                    opp.SpecialMargin__c = mapOpportunities.get(objOppItem.OpportunityId).SpecialMargin__c+((objOppItem.SpecialMargin__c*objOppItem.TotalPrice)/100);  
                }else{
                    opp.SpecialMargin__c = mapOpportunities.get(objOppItem.OpportunityId).SpecialMargin__c;
                }
                mapOpportunities.put(objOppItem.OpportunityId,opp);
            }else
            {
                Opportunity opp = New Opportunity();
                opp.Id = objOppItem.OpportunityId;
                opp.MSPMargin__c = (objOppItem.MSPMargin__c*objOppItem.Quantity*objOppItem.ListPrice)/100;
                if(objOppItem.TotalPrice !=null && objOppItem.GrossMargin__c !=null)
                {
                	opp.GrossMargin__c = (objOppItem.GrossMargin__c*objOppItem.TotalPrice)/100;
                }
                if(objOppItem.TotalPrice !=null && objOppItem.SpecialMargin__c !=null)
                {
                    opp.SpecialMargin__c = (objOppItem.SpecialMargin__c*objOppItem.TotalPrice)/100;
                }
                mapOpportunities.put(objOppItem.OpportunityId,opp);
            }
        }
        for(Id oppid : mapOpportunities.keyset())
        {
            if(mapMSPItems.containskey(oppid))
            {
                system.debug('--msp--'+mapOpportunities.get(oppid).MSPMargin__c);
                system.debug('--marg--'+mapMSPItems.get(oppid));
                system.debug('--gs--'+mapOpportunities.get(oppid).GrossMargin__c);
                system.debug('--marg--'+mapGrossItems.get(oppid));
                Opportunity opp = New Opportunity();
                opp.Id = oppid;
                opp.MSPMargin__c = (mapOpportunities.get(oppid).MSPMargin__c/mapMSPItems.get(oppid))*100;
                if(mapOpportunities.get(oppid).GrossMargin__c !=null && mapGrossItems.get(oppid) !=null)
                {
                	opp.GrossMargin__c = (mapOpportunities.get(oppid).GrossMargin__c/mapGrossItems.get(oppid))*100;
                }
                if(mapOpportunities.get(oppid).SpecialMargin__c !=null && mapOpportunities.get(oppid).SpecialMargin__c !=0 && mapGrossItems.get(oppid) !=null)
                {
                	opp.SpecialMargin__c = (mapOpportunities.get(oppid).SpecialMargin__c/mapGrossItems.get(oppid))*100;
                }
                mapOpportunities.put(oppid,opp);
                system.debug('--opp--'+opp);
            }
        }
        update mapOpportunities.values();
        stopRecurssion = false;
        system.debug('--opp--'+mapOpportunities.values());
    }
    public static void updateRateContractQuantity(List<OpportunityLineItem> listOppItems)
    {
        Set<Id> oppIds = New Set<Id>();
        for(OpportunityLineItem objOppItem : listOppItems)
        {
            oppIds.add(objOppItem.OpportunityId);
        }
        Set<Id> accIds = New Set<Id>();
        for(Opportunity objopp : [SELECT Id,AccountId,Opportunity_Type__c from Opportunity WHERE Id=:oppIds and Opportunity_Type__c ='Rate Contract'])
        {
            accIds.add(objopp.AccountId);
        }
        if(accIds.size() > 0)
        {
            List<RateContract__c> listRateContracts = New List<RateContract__c>();
            Map<String,Decimal> mapOppItems = New Map<String,Decimal>();
            for(Opportunity objopp : [SELECT Id,AccountId,(SELECT Id,Product2Id,ProductCode,Quantity from Opportunitylineitems) from Opportunity WHERE AccountId=:accIds and Opportunity_Type__c ='Rate Contract'])
            {
                if(objopp.Opportunitylineitems.size() > 0)
                {
                    for(OpportunityLineItem objOppItem : objopp.Opportunitylineitems)
                    {
                        String productcode = objopp.AccountId+'-'+objOppItem.ProductCode;
                        if(!mapOppItems.containskey(productcode))
                        {
                            mapOppItems.put(productcode,objOppItem.Quantity);
                        }else
                        {
                            mapOppItems.put(productcode,mapOppItems.get(productcode)+objOppItem.Quantity);
                        }
                    }
                }
            }
            for(RateContract__c objRateContract : [SELECT Id,Product__c,ProductCode__c,Account__c FROM RateContract__c WHERE Account__c=:accIds])
            {
                String name = objRateContract.Account__c+'-'+objRateContract.ProductCode__c;
                if(mapOppItems.containskey(name))
                {
                    objRateContract.QuantityDelivered__c = mapOppItems.get(name);
                    listRateContracts.add(objRateContract);
                }
            }
            if(listRateContracts.size() > 0)
            {
                Update listRateContracts;
            }
        }
    }
  	public static void updateRCSalesPrice(List<OpportunityLineItem> listOppItems)
    {
        Set<Id> oppIds = New Set<Id>();
        Set<Id> productIds = New Set<Id>();
        Date today = System.today();
        for(OpportunityLineItem objOppItem : listOppItems)
        {
            oppIds.add(objOppItem.OpportunityId);
            productIds.add(objOppItem.Product2Id);
        }
        if(oppIds.size() > 0)
        {
            Set<Id> accIds = New Set<Id>();
            Set<Id> distributorIds = New Set<Id>();
            Set<Id> partnerIds = New Set<Id>();
            Map<Id,Opportunity> mapopportunities = New Map<Id,Opportunity>();
            Map<Id,Partner__c> mapPartners = New Map<Id,Partner__c>();
            for(Opportunity objOpp : [SELECT Id,AccountId,Account.RateContractStartDate__c,Account.RateContractEndDate__c,Account.RateContractStatus__c,Distributor_Accounts__c,Opportunity_Type__c,(SELECT Id,PartnerName__c FROM Partner__r) 
                                      FROM Opportunity 
                                      WHERE Id =:oppIds
                                      AND Opportunity_Type__c = 'Rate Contract'
                                      AND Account.RateContractStartDate__c <=today 
                                      AND Account.RateContractEndDate__c >=today 
                                      AND Account.RateContractStatus__c ='Approved'])
            {
                mapopportunities.put(objOpp.Id,objOpp);
                accIds.add(objOpp.AccountId);
                if(objOpp.Distributor_Accounts__c != null){
                    distributorIds.add(objOpp.Distributor_Accounts__c);
                }else if(!objOpp.Partner__r.isEmpty()){
                    distributorIds.add(objOpp.Partner__r[0].PartnerName__c);
                }
            }
            if(!accIds.isEmpty())
            {
                for(Partner__c objPartner :[SELECT Id,Distributor__c,PartnerName__c,Opportunity__c 
                                            FROM Partner__c 
                                            WHERE PartnerName__c =:distributorIds 
                                            OR Distributor__c =:distributorIds])
                {
                    if(objPartner.Opportunity__c == null)
                    {
                        partnerIds.add(objPartner.Id);
                    }
                    if(objPartner.PartnerName__c !=null && objPartner.Opportunity__c !=null)
                    {
                        mapPartners.put(objPartner.Opportunity__c,objPartner);
                    }
                }
                
                Map<String,RateContract__c> mapAccRateContracts = New Map<String,RateContract__c>();
                system.debug('--partnerIds--'+partnerIds);
                if(!partnerIds.isEmpty())
                {
                    for(RateContract__c objRateContract: [SELECT Id,Product__c,Account__c,PartnerDistributor__c,ProductCode__c,CustomerTransferPrice__c,DistributorTransferPrice__c,SITransferPrice__c,BuyingPrice__c 
                                                          FROM RateContract__c
                                                          WHERE PartnerDistributor__r.RCApprovalStatus__c ='Approved'
                                                          AND PartnerDistributor__c =:partnerIds
                                                          AND Product__c =:productIds])
                    {
                        if(objRateContract.PartnerDistributor__c != null)
                        {
                            String name = objRateContract.Account__c+'-'+objRateContract.Product__c;
                            mapAccRateContracts.put(name,objRateContract);
                        }
                    }
                }else{
                    for(RateContract__c objRateContract: [SELECT Id,Product__c,Account__c,PartnerDistributor__c,ProductCode__c,CustomerTransferPrice__c,DistributorTransferPrice__c,SITransferPrice__c,BuyingPrice__c 
                                                          FROM RateContract__c
                                                          WHERE Account__r.RateContractStartDate__c <=today 
                                                          AND Account__r.RateContractEndDate__c >=today 
                                                          AND Account__r.RateContractStatus__c ='Approved'
                                                          AND Account__c =:accIds
                                                          AND Product__c =:productIds])
                    {
                        system.debug('--objRateContract--'+objRateContract);
                        if(objRateContract.Account__c != null)
                        {
                            String name = objRateContract.Account__c+'-'+objRateContract.Product__c;
                            mapAccRateContracts.put(name,objRateContract);
                        }
                    }
                }
                system.debug('--mapAccRateContracts--'+mapAccRateContracts);
                for(OpportunityLineItem objOppItem : listOppItems)
                {
                    string accname;
                    system.debug('--dis--'+mapopportunities.get(objOppItem.OpportunityId).Distributor_Accounts__c);
                    system.debug('--partner--'+mapPartners.containsKey(objOppItem.OpportunityId));
                    system.debug('--obj--'+objOppItem.Product2Id);
                    system.debug('--acc--'+mapAccRateContracts.containskey(mapopportunities.get(objOppItem.OpportunityId).AccountId));
                    if(mapopportunities.get(objOppItem.OpportunityId).Distributor_Accounts__c !=null)
                    {
                        accname = mapopportunities.get(objOppItem.OpportunityId).Distributor_Accounts__c+'-'+objOppItem.Product2Id;
                        if(mapAccRateContracts.containsKey(accname))
                        {
                            objOppItem.UnitPrice = mapAccRateContracts.get(accname).DistributorTransferPrice__c;
                        }else{
                            objOppItem.adderror('This Product is not in the Rate Contract');
                        }
                    }else if(mapPartners.containsKey(objOppItem.OpportunityId))
                    {
                        accname = mapPartners.get(objOppItem.OpportunityId).PartnerName__c+'-'+objOppItem.Product2Id;
                        system.debug('--accname--'+accname);
                        if(mapAccRateContracts.containsKey(accname))
                        {
                            objOppItem.UnitPrice = mapAccRateContracts.get(accname).SITransferPrice__c;
                        }else{
                            objOppItem.adderror('This Product is not in the Rate Contract');
                        }
                    }else 
                    {
                        accname = mapopportunities.get(objOppItem.OpportunityId).AccountId+'-'+objOppItem.Product2Id;
                        system.debug('--mapAccRateContracts--'+mapAccRateContracts);
                        if(mapAccRateContracts.containsKey(accname))
                        {
                            objOppItem.UnitPrice = mapAccRateContracts.get(accname).CustomerTransferPrice__c;
                        }else{
                            objOppItem.adderror('This Product is not in the Rate Contract');
                        }
                    }
                }
            }else{
                for(OpportunityLineItem objOppItem : listOppItems)
                {
                    if(objOppItem.Opportunity.Opportunity_Type__c == 'Rate Contract')
                    {
                        objOppItem.adderror('Please check the Rate Contract details.');
                    }
                }
            }
        }
    }
}