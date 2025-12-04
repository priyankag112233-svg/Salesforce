public class LockRecords 
{
	@InvocableMethod(label='Returns Opportunity Lock Status')
	Public Static List<String> lockRecord(List<Id> recordIds)
    {
        List<String> mesg = new List<String>();
        try
        {
            List<ProcessInstance> pendingApprovals = [
                SELECT Id, Status 
                FROM ProcessInstance 
                WHERE TargetObjectId = :recordIds 
                AND Status = 'Pending'
            ];
            if(pendingApprovals.isEmpty())
            {
                for(Opportunity opp :[SELECT Id FROM Opportunity WHERE Id =:recordIds]){
                    system.debug('---'+opp);
                    if(Approval.isLocked(opp.Id))
                    {
                        system.debug('---'+opp);
                        mesg.add('Record is Locked.');
                    }
                }
            }
            
        }catch(exception e)
        {
            
		}
        return mesg;
    }
    @AuraEnabled(Cacheable = true)
	Public Static List<Opportunity> GetLockedOpportunities()
    {
        List<Opportunity> opportunityList = new List<Opportunity>();
        for(Opportunity opp :[SELECT Id, Name, StageName,AccountId, Account.Name, CloseDate, Createddate, LastModifiedDate,Amount,Owner.Name, OwnerId
                              FROM Opportunity 
                              WHERE StageName !='Closed Won' 
                              AND StageName !='Closed Lost' 
                              AND StageName !='Cancelled' 
                              AND Id NOT IN (
                                  SELECT TargetObjectId 
                                  FROM ProcessInstance 
                                  WHERE Status = 'Pending' AND TargetObject.Type = 'Opportunity'
                              ) Order By Owner.Name ASC]) 
        {
            if(Approval.isLocked(opp.Id))
            {
                opportunityList.add(opp);
            }
        }
        system.debug('--'+opportunityList.size());
        return opportunityList;
    }
    @AuraEnabled(Cacheable = true)
	Public Static List<Account> GetLockedAccounts()
    {
        List<Account> accountList = new List<Account>();
        for(Account acc :[SELECT Id, Name,RecordType.Name, Createddate, LastModifiedDate,Owner.Name
                          FROM Account 
                          WHERE Id NOT IN (
                              SELECT TargetObjectId 
                              FROM ProcessInstance 
                              WHERE Status = 'Pending' AND TargetObject.Type = 'Account'
                          ) Order By Owner.Name ASC]) 
        {
            if(Approval.isLocked(acc.Id))
            {
                accountList.add(acc);
            }
        }
        system.debug('--'+accountList.size());
        return accountList;
    }
}