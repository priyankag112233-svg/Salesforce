public class InActiveOpportunityProductsReport 
{
	@InvocableMethod(label='Send Opportunity without Products Report for 5 days')
	public static void sendReport(){
        
        Map<Id,List<Opportunity>> mapOpportunities = new Map<Id,List<Opportunity>>();

        List<Opportunity> opportunityList = new List<Opportunity>();
        Date lockeddate = system.today()-32;
        system.debug('--lockeddate--'+lockeddate);
        if(Test.isRunningTest()){
            opportunityList = [SELECT Id,Name,OwnerId,Owner.Email,Owner.Name,StageName,LastModifiedDate,AccountId,Account.Name,Technical_Manager__c,TMAssignedDate__c
                               FROM Opportunity];
        }else{
            opportunityList = [SELECT Id,Name,StageName,AccountId,Account.Name,OwnerId,Owner.Name,LastModifiedDate,Technical_Manager__c,TMAssignedDate__c
                               FROM Opportunity 
                               WHERE NumberofProducts__c = 0
                               AND (TMAssignedDate__c != LAST_N_DAYS:5 OR TMAssignedDate__c =null)
                               AND StageName !='Closed Won' 
                               AND StageName !='Closed Lost' 
                               AND StageName !='Cancelled' 
                               AND StageName !='Rescheduled' order by LastModifiedDate Desc];
        }
        system.debug('---'+opportunityList);
        if(!opportunityList.isEmpty())
        {
            for(Opportunity opp : opportunityList)
            {
                if(mapOpportunities.containskey(opp.Technical_Manager__c)){
                    List<Opportunity> oppList = mapOpportunities.get(opp.Technical_Manager__c);
                    oppList.add(opp);
                    mapOpportunities.put(opp.Technical_Manager__c,oppList);
                }else{
                    mapOpportunities.put(opp.Technical_Manager__c,new List<Opportunity>{opp});
                }
            }
    
            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
            Map<Id,User> mapUsers = new Map<Id, User>([SELECT Id,Name,Email,DelegatedApproverId 
                                                        FROM User 
                                                        WHERE IsActive=true]);
            if(!mapOpportunities.isEmpty()){
                for (Id ownerId : mapOpportunities.keySet()) {
                    string body = '<table style="border-collapse: collapse;border-spacing: 0;width: 100%;border: 1px solid #ddd;" border="1"><tr style="background-color: #d9d7d7"><th><b>Opportunity Name</b></th><th><b>Account Name</b></th><th><b>Stage</b></th><th><b>Opportunity Owner</b></th><th><b>Last Modified Date</b></th></tr>';
                    List<Opportunity> opptyList = mapOpportunities.get(ownerId);
                    if(!opptyList.isEmpty()){
                        for (Opportunity opp : opptyList) {
                            body = body+'<tr><td>'+opp.Name+'</td><td>'+opp.Account.Name+'</td><td>'+opp.StageName+'</td><td>'+opp.Owner.Name+'</td><td>'+opp.LastModifiedDate.format('d/MM/y')+'&nbsp;'+opp.LastModifiedDate.format('K:mm:s a')+'</td></tr>';
                        }
                        body = '<br/>Total Opportunities: &nbsp;'+opptyList.size()+'<br/><br/>'+body;
                        body = body+'</table>';
                        
                        List<String> toEmails = new List<String>();
                        String ccemail = label.InActive_Account_Report_Emails;
                        List<String> ccEmails = ccemail.split(',');
                        string ownerName;
                        if(mapUsers.containskey(ownerId)){
                            toEmails.add(mapUsers.get(ownerId).Email);
                            ownerName = mapUsers.get(ownerId).Name;
                        }
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setToAddresses(toEmails);
                        email.setCcAddresses(ccEmails);
                        email.setSubject(ownerName+' Opportunity without Products Report');
                        
                        Messaging.EmailFileAttachment attach = attachementBuilder(body);
        
                        email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach}); 
                        string body1 = 'Hi '+ownerName+',<br/><br/> Please find attached the opportunity report where no products have been added for the past five days.';
                        email.setHtmlBody(body1);
                        mails.add(email);
                    }
                }
            }
            Messaging.sendEmail(mails);
        }
    }
    public static Messaging.EmailFileAttachment attachementBuilder(string body)
    {
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        attach.setContentType('application/pdf');
        attach.setFileName(system.now().format('d/MM/y')+' Opportunity without Products Report');
        attach.setInline(true);
        attach.Body = Blob.toPDF(body);
        return attach;
    }
}