public class GetSpecialProducts 
{
	@InvocableMethod(label='Get Special/Non-Standard products')
	public static List<List<Opportunity>> getOpportunitiesInLists()
    {
        List<Opportunity> opportunityList = [SELECT Id,Name,AccountId,Account.Name,StageName,OwnerId,Owner.Name 
                                             FROM Opportunity
                                             WHERE Id In (SELECT OpportunityId 
                                                           FROM OpportunityLineItem 
                                                           WHERE MOQApproval__c !='Approved' 
                                                           AND MOQApproval__c !='Rejected'
                                                           AND MOQApprovalRequired__c = true
                                                           AND (ProductFamily__c ='Special product' Or ProductFamily__c ='Non-Standard product'))
                                             AND StageName !='Closed Won'
                                             AND StageName !='Closed Lost'
                                             AND StageName !='Cancelled'
                                             AND StageName !='Rescheduled'
                                            ];
        List<List<Opportunity>> opportunitiesList = new List<List<Opportunity>>();
        opportunitiesList.add(opportunityList);
        return opportunitiesList;
    }
}