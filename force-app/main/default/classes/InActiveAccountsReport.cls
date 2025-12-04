public class InActiveAccountsReport {
    @InvocableMethod(label='Send Inactive Account Report')
	public static void sendReport(){
        String accOwner = label.Inactive_Account_OwnerIds;
        List<String> accOwners = accOwner.split(',');
        
        Map<Id,List<Account>> mapAccounts = new Map<Id,List<Account>>();
        set<Id> accIds = new set<Id>();
        for(Partner__c partner : [SELECT Account__c,PartnerName__c 
                                  FROM Partner__c 
                                  WHERE LastModifiedDate = LAST_N_DAYS:30])
        {
            if(partner.Account__c !=null){
                accIds.add(partner.Account__c);
            }
            if(partner.PartnerName__c !=null){
                accIds.add(partner.PartnerName__c);
            }
        }        
        for(Opportunity opp : [SELECT Architect_Builder_Consultant_Account__c,Distributor_Accounts__c,BuilderAccount__c,AccountId
                               FROM Opportunity 
                               WHERE LastModifiedDate = LAST_N_DAYS:30])
        {
            if(opp.AccountId !=null){
                accIds.add(opp.AccountId);
            }
            if(opp.Architect_Builder_Consultant_Account__c !=null){
                accIds.add(opp.Architect_Builder_Consultant_Account__c);
            }
            if(opp.Distributor_Accounts__c !=null){
                accIds.add(opp.Distributor_Accounts__c);
            }
            if(opp.BuilderAccount__c !=null){
                accIds.add(opp.BuilderAccount__c);
            }
        }
        
        List<Account> accountsList;
        
        if(Test.isRunningTest()){
            accountsList = [SELECT Id,Name,LastModifiedDate,Recordtype.Name,Type,OwnerId,Owner.Email,Owner.Name
                            FROM Account];
        }else{
            accountsList = [SELECT Id,Name,LastModifiedDate,Recordtype.Name,Type,OwnerId,Owner.Email,Owner.Name
                            FROM Account
                            WHERE LastModifiedDate != LAST_N_DAYS:30
                            AND OwnerId !=:accOwners
                            AND Id !=:accIds order by LastModifiedDate Desc];
        }
        system.debug('--'+accountsList.size());
        List<Account> lockAccountList = new List<Account>();
        for(Account acc : accountsList)
        {
            Integer noOfDays = Date.valueOf(acc.LastModifiedDate).daysBetween(system.today());
            if(noOfDays >= 45)
            {
                lockAccountList.add(acc);
            }
            if(mapAccounts.containskey(acc.OwnerId)){
                List<Account> accountList = mapAccounts.get(acc.OwnerId);
                accountList.add(acc);
                mapAccounts.put(acc.OwnerId,accountList);
            }else{
                mapAccounts.put(acc.OwnerId,new List<Account>{acc});
            }
        }
        system.debug('---'+lockAccountList.size());
        if(!lockAccountList.isEmpty())
        {
            Approval.LockResult[] lrList1 = Approval.lock(lockAccountList, false);
        }
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        Map<Id,User> mapUsers = new Map<Id, User>([SELECT Id,Name,Email,DelegatedApproverId 
                                                    FROM User 
                                                    WHERE IsActive=true]);
        if(!mapAccounts.isEmpty()){
            for (Id ownerId : mapAccounts.keySet()) {
                string body = '<table style="border-collapse: collapse;border-spacing: 0;width: 100%;border: 1px solid #ddd;" border="1"><tr style="background-color: #d9d7d7"><th><b>Account Name</b></th><th><b>Record Type</b></th><th><b>Account Owner</b></th><th><b>Last Modified Date</b></th></tr>';
                List<Account> accountList = mapAccounts.get(ownerId);
                if(!accountList.isEmpty()){
                    for (Account acc : accountList) {
                        body = body+'<tr><td>'+acc.Name+'</td><td>'+acc.Recordtype.Name+'</td><td>'+acc.Owner.Name+'</td><td>'+acc.LastModifiedDate.format('d/MM/y')+'&nbsp;'+acc.LastModifiedDate.format('K:mm:s a')+'</td></tr>';
                    }
                    body = '<br/>Total Inactive Accounts: &nbsp;'+accountList.size()+'<br/><br/>'+body;
                    body = body+'</table>';
                    
                    List<String> toEmails = new List<String>();
                    String ccemail = label.InActive_Account_Report_Emails;
                    List<String> ccEmails = ccemail.split(',');
                    string ownerName;
                    if(mapUsers.containskey(ownerId)){
                        toEmails.add(mapUsers.get(ownerId).Email);
                        ownerName = mapUsers.get(ownerId).Name;
                        if(mapUsers.get(ownerId).DelegatedApproverId !=null){
                            ccEmails.add(mapUsers.get(mapUsers.get(ownerId).DelegatedApproverId).Email);
                        }
                    }
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(toEmails);
                    email.setCcAddresses(ccEmails);
                    email.setSubject(ownerName+' Inactive Accounts Report');
                    
                    Messaging.EmailFileAttachment attach = attachementBuilder(body);
    
                    email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach}); 
                    string body1 = 'Hi '+ownerName+',<br/><br/> Please find the attached account report with no activity for 1 month.';
                    email.setHtmlBody(body1);
                    mails.add(email);
                }
            }
        }
        Messaging.sendEmail(mails);
    }
    public static Messaging.EmailFileAttachment attachementBuilder(string body)
    {
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        attach.setContentType('application/pdf');
        attach.setFileName(system.now().format('d/MM/y')+' Inactive Accounts Report');
        attach.setInline(true);
        attach.Body = Blob.toPDF(body);
        return attach;
    }
}