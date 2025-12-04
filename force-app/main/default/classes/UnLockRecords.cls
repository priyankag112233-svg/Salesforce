public class UnLockRecords {
    @InvocableMethod(label='Unlock Records from to edit')
    Public Static List<String> unLockRecord(List<Id> recordIds)
    {
        List<String> errorMsg = new List<String>();
        List<Opportunity> opportunityList = new List<Opportunity>();
        List<Account> accountList = new List<Account>();
        Map<id,User> mapusers = new Map<id,User>([SELECT Id,DelegatedApproverId,ProfileId,Profile.Name FROM User Where IsActive=true]);
        
        try
        {
            Account acc = [SELECT Id, Name, OwnerId
                           FROM Account
                           WHERE Id IN :recordIds];
			system.debug('-acc-'+acc);
            if(acc !=null)
            {
                if(!Approval.isLocked(acc.Id)){
                    errorMsg.add('Record is not Locked.');
                }else if(Approval.isLocked(acc.Id) && mapusers.get(UserInfo.getUserId()).Profile.Name == 'System Administrator')
                {
                    accountList.add(acc);
                }else if(Approval.isLocked(acc.Id) && mapusers.get(acc.OwnerId).DelegatedApproverId != null && mapusers.get(UserInfo.getUserId()).Profile.Name != 'System Administrator'){
                    if(UserInfo.getUserId() == mapusers.get(acc.OwnerId).DelegatedApproverId)
                    {
                        accountList.add(acc);
                    }else if(UserInfo.getUserId() != mapusers.get(acc.OwnerId).DelegatedApproverId)
                    {
                        errorMsg.add('Please reach out the Manager/Admin to unlock the Account.');
                    }
                }
                else if(Approval.isLocked(acc.Id) && mapusers.get(acc.OwnerId).DelegatedApproverId == null)
                {
                    errorMsg.add('Please reach out the Manager/Admin to unlock the Account.');
                }
                system.debug('-accountList-'+accountList);
                if(!accountList.isEmpty()){
                    Approval.UnlockResult[] lrList1 = Approval.unlock(accountList, false);
                }
            }
        }catch(exception e){
            Opportunity opp = [SELECT Id, Name, OwnerId
                               FROM Opportunity
                               WHERE Id IN :recordIds];
            
            if(opp !=null)
            {
                if(!Approval.isLocked(opp.Id)){
                    errorMsg.add('Record is not Locked.');
                }else if(Approval.isLocked(opp.Id) && mapusers.get(UserInfo.getUserId()).Profile.Name == 'System Administrator')
                {
                    opportunityList.add(opp);
                }else if(Approval.isLocked(opp.Id) && mapusers.get(opp.OwnerId).DelegatedApproverId != null && mapusers.get(UserInfo.getUserId()).Profile.Name != 'System Administrator'){
                    system.debug('-manager-'+mapusers.get(opp.OwnerId).DelegatedApproverId);
                    system.debug('-Id-'+UserInfo.getUserId());
                    if(UserInfo.getUserId() == mapusers.get(opp.OwnerId).DelegatedApproverId)
                    {
                        opportunityList.add(opp);
                    }else if(UserInfo.getUserId() != mapusers.get(opp.OwnerId).DelegatedApproverId)
                    {
                        errorMsg.add('Please reach out the Manager/Admin to unlock the opportunity.');
                    }
                }
                else if(Approval.isLocked(opp.Id) && mapusers.get(opp.OwnerId).DelegatedApproverId == null)
                {
                    errorMsg.add('Please reach out the Manager/Admin to unlock the opportunity.');
                }
                system.debug('-opportunityList-'+opportunityList);
                if(!opportunityList.isEmpty()){
                    Approval.UnlockResult[] lrList1 = Approval.unlock(opportunityList, false);
                }
            }
        }
        return errorMsg;
    }
}