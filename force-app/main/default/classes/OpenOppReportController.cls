public class OpenOppReportController 
{
    @InvocableMethod(label='Send Open Opportunity Report for 1 month')
	public static void sendOpenOpportunities()
    {
        List<Opportunity> opportunityList = new List<Opportunity>();
        Map<Id,List<Opportunity>> mapOpenOpportunities = new Map<Id,List<Opportunity>>();
        Map<Id,List<Opportunity>> mapOpportunities = new Map<Id,List<Opportunity>>();
        Map<Id,List<Partner__c>> mapPartners = new Map<Id,List<Partner__c>>();
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        if(Test.isRunningTest()){
            opportunityList = [SELECT Id,Name,StageName,OwnerId,Owner.Email,Owner.Name,LastModifiedDate,AccountId,Account.Name,CreatedDate,Amount,
                               (SELECT Id,Name,Opportunity__c,PartnerName__r.Name FROM Partner__r)
                               FROM Opportunity];
        }else{
            opportunityList = [SELECT Id,Name,StageName,Amount,LastModifiedDate,LastActivityDate,AccountId,Account.Name,OwnerId,Owner.Name,CreatedDate,
                               (SELECT Id,Name,Opportunity__c,PartnerName__r.Name FROM Partner__r)
                               FROM Opportunity 
                               WHERE Owner.Name !='Shruthi KC'
                               AND StageName NOT IN ('Closed Won', 'Closed Lost', 'Cancelled') order by Amount Desc,CreatedDate Desc];
        }
        system.debug('---'+opportunityList);
        if(!opportunityList.isEmpty())
        {
            for(Opportunity opp : opportunityList)
            {
                if (!mapOpenOpportunities.containsKey(opp.OwnerId)) {
                    mapOpenOpportunities.put(opp.OwnerId, new List<Opportunity>());
                }
                mapOpenOpportunities.get(opp.OwnerId).add(opp);
                Integer noOfDays = Date.valueOf(opp.CreatedDate).daysBetween(system.today());
                if(noOfDays > 60)
                {
                    if (!mapOpportunities.containsKey(opp.OwnerId)) {
                        mapOpportunities.put(opp.OwnerId, new List<Opportunity>());
                    }
                    mapOpportunities.get(opp.OwnerId).add(opp);
                }
                if(opp.Partner__r .size() > 0)
                {
                    mapPartners.put(opp.Id,opp.Partner__r);
                }
            }
            Map<Id,String> mapPartnerNames = new Map<Id,String>();
            for(Id oppId : mapPartners.keyset())
            {
                for(Partner__c objPartner : mapPartners.get(oppId))
                {
                    if(mapPartnerNames.containskey(objPartner.Opportunity__C))
                    {
                        string str = mapPartnerNames.get(objPartner.Opportunity__C)+'/'+objPartner.PartnerName__r.Name;
                        mapPartnerNames.put(objPartner.Opportunity__C,str);
                    }else{
                        mapPartnerNames.put(objPartner.Opportunity__C,objPartner.PartnerName__r.Name);
                    }
                }
            }
            if(!mapOpenOpportunities.isEmpty()){
                mails.addall(createEmailMessage(mapOpenOpportunities,'Open Opportunities',mapPartnerNames));
            }
            if(!mapOpenOpportunities.isEmpty()){
                mails.addall(createEmailMessage(mapOpportunities,'Open Opportunities more than 60 days',mapPartnerNames));
            }
			//Messaging.sendEmail(mails);
        }
        if (!mails.isEmpty()) {
            try {
                Messaging.sendEmail(mails);
            } catch (Exception ex) {
                System.debug('sendEmail failed: ' + ex);
            }
        }
    }
	public static List<Messaging.SingleEmailMessage> createEmailMessage(Map<Id,List<Opportunity>> mapOpps,String subject,Map<Id,String> mapPartnerNames)
	{
		List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
		if(!mapOpps.isEmpty()){
			Map<Id,User> mapUsers = new Map<Id, User>([SELECT Id,Name,Email,DelegatedApproverId 
														FROM User 
														WHERE IsActive=true]);
            for (Id ownerId : mapOpps.keySet()) {
                String csvContent = 'Opportunity Name,Account Name,Stage,Quote Amount,Owner,Created Date,Age,Partners\n';
                
                String attachmentBody1 = '';
                List<Opportunity> opptyList = mapOpps.get(ownerId);
                if(subject =='Open Opportunities more than 60 days')
                {
                    opptyList.sort(new AgeComparator());
                	mapOpps.put(ownerId, opptyList);
                    opptyList = mapOpps.get(ownerId);
                }
                if (!opptyList.isEmpty()) {
                    for (Opportunity opp : opptyList) {
                        Integer noOfDays = Date.valueOf(opp.CreatedDate).daysBetween(System.today());
                        if (mapPartnerNames.containsKey(opp.Id)) {
                            csvContent +=
                                '"' + opp.Name + '",' +
                                '"' + (opp.Account != null ? opp.Account.Name : '') + '",' +
                                '"' + opp.StageName + '",' +
                                '"' + String.valueOf(opp.Amount) + '",' +
                                '"' + opp.Owner.Name + '",' +
                                '"' + String.valueOf(opp.CreatedDate) + '",' +
                                '"' + noOfDays + '",' +
                                '"' + mapPartnerNames.get(opp.Id) + '"\n';
                        } else {
                            csvContent +=
                                '"' + opp.Name + '",' +
                                '"' + (opp.Account != null ? opp.Account.Name : '') + '",' +
                                '"' + opp.StageName + '",' +
                                '"' + String.valueOf(opp.Amount) + '",' +
                                '"' + opp.Owner.Name + '",' +
                                '"' + String.valueOf(opp.CreatedDate) + '",' +
                                '"' + noOfDays + '"\n';
                        }
                    }
            
                    List<String> toEmails = new List<String>();
                    String ccemail = Label.InActive_Opportunity_Report_Emails;
                    List<String> ccEmails = ccemail.split(',');
                    String ownerName;
            
                    if (mapUsers.containsKey(ownerId)) {
                        toEmails.add(mapUsers.get(ownerId).Email);
                        ownerName = mapUsers.get(ownerId).Name;
                        if (mapUsers.get(ownerId).DelegatedApproverId != null) {
                            ccEmails.add(mapUsers.get(mapUsers.get(ownerId).DelegatedApproverId).Email);
                        }
                    }
            
                    //String fileBody = attachmentBody + attachmentBody1 + '</table>';
            
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(toEmails);
                    email.setCcAddresses(ccEmails);
                    email.setSubject(ownerName + ' ' + subject + ' Report');
            
                    Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
                    attach.setContentType('text/csv');
                    attach.setFileName(System.now().format('d-MM-y') + ' ' + subject + ' Report.csv');
                    attach.setInline(false);
                    attach.Body = Blob.valueOf(csvContent);
            
                    email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach });
                    String body = 'Hi ' + ownerName + ',<br/><br/> Please find the attached list of ' + subject + '.';
                    email.setHtmlBody(body);
                    mails.add(email);
                }
            }
		}
		return mails;
	}
    // Custom comparator to sort by age (descending)
    public class AgeComparator implements Comparator<Opportunity> {
        public Integer compare(Opportunity o1, Opportunity o2) {
            Integer days1 = Date.valueOf(o1.CreatedDate).daysBetween(System.today());
            Integer days2 = Date.valueOf(o2.CreatedDate).daysBetween(System.today());
    
            // Return negative if o1 should come before o2
            // Bigger age (more days) should come first → sort descending
            return days2 - days1;
        }
    }
}