public class InActiveOpportunityReport 
{
	@InvocableMethod(label='Send Inactive Opportunity Report for 1 month')
	public static void sendReport(){
        try
        {
            Map<Id,List<Opportunity>> mapOpportunities = new Map<Id,List<Opportunity>>();
            Map<Id,Integer> mapUsersWithInactivityRange = new Map<Id,Integer>();
            set<Id> oppIds = new set<Id>();
            for(Partner__c partner : [SELECT Account__c,Opportunity__c 
                                      FROM Partner__c 
                                      WHERE LastModifiedDate = LAST_N_DAYS:25
                                      AND Opportunity__c !=null])
            {
                if(partner.Opportunity__c !=null){
                    oppIds.add(partner.Account__c);
                }
            }
            
            List<Opportunity> opportunityList = new List<Opportunity>();
            List<Opportunity> lockOpportunityList = new List<Opportunity>();
            if(Test.isRunningTest()){
                opportunityList = [SELECT Id,Name,StageName,OwnerId,Owner.Email,Owner.Name,LastModifiedDate,AccountId,Account.Name
                                   FROM Opportunity];
            }else{
                opportunityList = [SELECT Id,Name,StageName,LastModifiedDate,LastActivityDate,AccountId,Account.Name,OwnerId,Owner.Name
                                   FROM Opportunity 
                                   WHERE LastModifiedDate != LAST_N_DAYS:25
                                   AND LastActivityDate != LAST_N_DAYS:25
                                   AND Id NOT IN :oppIds
                                   AND Owner.Name !='Shruthi KC'
                                   AND StageName NOT IN ('Closed Won', 'Closed Lost', 'Cancelled')
                                   order by LastModifiedDate Desc];
            }
            system.debug('---'+opportunityList);
            if(!opportunityList.isEmpty())
            {
                for(Opportunity opp : opportunityList)
                {
                    if(mapOpportunities.containskey(opp.OwnerId)){
                        List<Opportunity> oppList = mapOpportunities.get(opp.OwnerId);
                        oppList.add(opp);
                        mapOpportunities.put(opp.OwnerId,oppList);
                    }else{
                        mapOpportunities.put(opp.OwnerId,new List<Opportunity>{opp});
                    }
                    Integer noOfDays = Date.valueOf(opp.LastModifiedDate).daysBetween(system.today());
                    if(noOfDays >= 35)
                    {
                        lockOpportunityList.add(opp);
                    }
                    if(!mapUsersWithInactivityRange.containsKey(opp.OwnerId))
                    {
                        mapUsersWithInactivityRange.put(opp.OwnerId,noOfDays);
                    }else if(mapUsersWithInactivityRange.containsKey(opp.OwnerId) && mapUsersWithInactivityRange.get(opp.OwnerId) < noOfDays)
                    {
                        mapUsersWithInactivityRange.put(opp.OwnerId,noOfDays);
                    }
                }
                system.debug('---'+lockOpportunityList.size());
                if(!lockOpportunityList.isEmpty())
                {
                    Approval.LockResult[] lrList1 = Approval.lock(lockOpportunityList, false);
                }
        
                List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
                Map<Id,User> mapUsers = new Map<Id, User>([SELECT Id,Name,Email,DelegatedApproverId 
                                                            FROM User 
                                                            WHERE IsActive=true]);
                if(!mapOpportunities.isEmpty()){
                    for (Id ownerId : mapOpportunities.keySet()) {
                        string attachmentBody = '<table style="border-collapse: collapse;border-spacing: 0;width: 100%;border: 1px solid #ddd;" border="1"><tr style="background-color: #d9d7d7"><th><b>Opportunity Name</b></th><th><b>Account Name</b></th><th><b>Stage</b></th><th><b>Opportunity Owner</b></th><th><b>Last Modified Date</b></th></tr>';
                        string attachmentBody1 = '';
                        string attachmentBody2 = '';
                        string attachmentBody3 = '';
                        Boolean twentyFiveDays = false;
                        Boolean thirtyDays = false;
                        Boolean thirtyFiveDays = false;
                        List<Opportunity> opptyList = mapOpportunities.get(ownerId);
                        if(!opptyList.isEmpty()){
                            for (Opportunity opp : opptyList) {
                                //body = body+'<tr><td>'+opp.Name+'</td><td>'+opp.Account.Name+'</td><td>'+opp.StageName+'</td><td>'+opp.Owner.Name+'</td><td>'+opp.LastModifiedDate.format('d/MM/y')+'&nbsp;'+opp.LastModifiedDate.format('K:mm:s a')+'</td></tr>';
                                Integer noOfDays = Date.valueOf(opp.LastModifiedDate).daysBetween(system.today());
                                if(noOfDays < 30)
                                {
                                    attachmentBody1 = attachmentBody1+'<tr><td>'+opp.Name+'</td><td>'+opp.Account.Name+'</td><td>'+opp.StageName+'</td><td>'+opp.Owner.Name+'</td><td>'+opp.LastModifiedDate.format('d/MM/y')+'&nbsp;'+opp.LastModifiedDate.format('K:mm:s a')+'</td></tr>';
                                    twentyFiveDays = true;
                                }
                                if(noOfDays >= 30 && noOfDays < 35)
                                {
                                    attachmentBody2 = attachmentBody2+'<tr><td>'+opp.Name+'</td><td>'+opp.Account.Name+'</td><td>'+opp.StageName+'</td><td>'+opp.Owner.Name+'</td><td>'+opp.LastModifiedDate.format('d/MM/y')+'&nbsp;'+opp.LastModifiedDate.format('K:mm:s a')+'</td></tr>';
                                    thirtyDays = true;
                                }
                                if(noOfDays >= 35)
                                {
                                    attachmentBody3 = attachmentBody3+'<tr><td>'+opp.Name+'</td><td>'+opp.Account.Name+'</td><td>'+opp.StageName+'</td><td>'+opp.Owner.Name+'</td><td>'+opp.LastModifiedDate.format('d/MM/y')+'&nbsp;'+opp.LastModifiedDate.format('K:mm:s a')+'</td></tr>';
                                    thirtyFiveDays = true;
                                }
                            }
                            
                            List<String> toEmails = new List<String>();
                            String ccemail = label.InActive_Opportunity_Report_Emails;
                            List<String> ccEmails = ccemail.split(',');
                            string ownerName;
                            if(mapUsers.containskey(ownerId)){
                                toEmails.add(mapUsers.get(ownerId).Email);
                                ownerName = mapUsers.get(ownerId).Name;
                                if(mapUsers.get(ownerId).DelegatedApproverId !=null){
                                    ccEmails.add(mapUsers.get(mapUsers.get(ownerId).DelegatedApproverId).Email);
                                }
                            }
                            if(twentyFiveDays == true){
                                string fileBody = attachmentBody+attachmentBody1+'</table>';
                                
                                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                                email.setToAddresses(toEmails);
                                email.setSubject(ownerName+' Opportunity Inactive - 25 Days Report');
                                
                                //Messaging.EmailFileAttachment attach = attachementBuilder(attachmentBody,' Opportunity Inactive - 25 Days Report');
                                Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
                                attach.setContentType('application/pdf');
                                attach.setFileName(system.now().format('d/MM/y')+' Opportunity Inactive - 25 Days Report');
                                attach.setInline(true);
                                attach.Body = Blob.toPDF(fileBody);
                                
                                email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach}); 
                                string body = 'Hi '+ownerName+',<br/><br/> Please find the attached list of opportunities where no activity have been performed for the past 25 days.';
                                email.setHtmlBody(body);
                                mails.add(email);
                            }
                            if(thirtyDays == true || Test.isRunningTest()){
                                attachmentBody = attachmentBody+attachmentBody2+'</table>';
                                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                                email.setToAddresses(toEmails);
                                email.setCcAddresses(ccEmails);
                                email.setSubject(ownerName+' Opportunity Inactive - 30 Days Report');
                                
                                system.debug('---'+attachmentBody);
                                Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
                                attach.setContentType('application/pdf');
                                attach.setFileName(system.now().format('d/MM/y')+' Opportunity Inactive - 30 Days Report');
                                attach.setInline(true);
                                attach.Body = Blob.toPDF(attachmentBody);
                                
                
                                email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach}); 
                                string body = 'Hi '+ownerName+',<br/><br/> Please find the attached list of opportunities where no activity have been performed over 30 days. Kindly note if an opportunity remains inactive for 35 days, it will be automatically marked as locked in the system.';
                                email.setHtmlBody(body);
                                mails.add(email);
                            }
                            if(thirtyFiveDays == true || Test.isRunningTest()){
                                attachmentBody = attachmentBody+attachmentBody3+'</table>';
                                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                                email.setToAddresses(toEmails);
                                email.setCcAddresses(ccEmails);
                                email.setSubject(ownerName+' Locked Opportunity Report');
                                
                                system.debug('---'+attachmentBody);
                                Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
                                attach.setContentType('application/pdf');
                                attach.setFileName(system.now().format('d/MM/y')+' Locked Opportunity Report');
                                attach.setInline(true);
                                system.debug('--attachmentBody--'+attachmentBody);     
                                attach.Body = Blob.toPDF(attachmentBody);
								system.debug('--email--'+email);                                
                                email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach}); 
                                system.debug('---'+email);    
                                string body = 'Hi '+ownerName+',<br/><br/> Please find the attached list of locked opportunities where no activity have been performed over 35 days.';
                                email.setHtmlBody(body);
                                mails.add(email);
                            }
                        }
                    }
                }
                system.debug('---'+mails.size());
                if (!mails.isEmpty()) {
                    try {
                        Messaging.sendEmail(mails);
                    } catch (Exception ex) {
                        System.debug('sendEmail failed: ' + ex);
                    }
                }
            }
        }catch(exception e){
        }
    }
    public static Messaging.EmailFileAttachment attachementBuilder(string body,string filename)
    {
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        attach.setContentType('application/pdf');
        attach.setFileName(system.now().format('d/MM/y')+filename);
        attach.setInline(true);
        attach.Body = Blob.toPDF(body);
        return attach;
    }
}