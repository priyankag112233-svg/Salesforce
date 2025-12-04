public class AccountTriggerHandler 
{
	Public Static void checkOwnerChange(List<Account> accountList,Map<Id,Account> oldAccountMap)
    {
        Set<Id> OwnerIds = new Set<Id>();
        for(Account acc : accountList)
        {
            if(acc.OwnerId != oldAccountMap.get(acc.Id).Ownerid)
            {
                OwnerIds.add(oldAccountMap.get(acc.Id).Ownerid);
            }
        }
        if(!OwnerIds.isEmpty())
        {
            Map<id,User> mapusers = new Map<Id,User>([SELECT Id,Name,Profile.Name,UserRoleId,UserRole.Name,DelegatedApproverId FROM User Where Id =: UserInfo.getUserId() OR Id =: OwnerIds]);
            Map<id,UserRole> mapuserRoles = new Map<id,UserRole>([SELECT Id,Name FROM UserRole]);
            for(Account acc : accountList)
            {
                if(!mapusers.get(UserInfo.getUserId()).Profile.Name.contains('Admin') && !mapuserRoles.get(mapusers.get(UserInfo.getUserId()).UserRoleId).Name.contains('Sales Head'))
                {
                    acc.adderror('Not Allowed to change Account Owner');
                }else  if(mapusers.get(UserInfo.getUserId()).UserRoleId !=null && mapuserRoles.get(mapusers.get(UserInfo.getUserId()).UserRoleId).Name.contains('Sales Head'))
                {
                    if(mapusers.get(oldAccountMap.get(acc.Id).OwnerId).DelegatedApproverId !=null && mapusers.get(oldAccountMap.get(acc.Id).OwnerId).DelegatedApproverId != UserInfo.getUserId())
                    {
                        acc.adderror('Not Allowed to change Account Owner');
                    }
                }
            }
        }
    }
}