public class InActiveActivityReport 
{
	@InvocableMethod(label='Monitor Daily Meetings and Freeze users')
	public static void checkDailyActivities(){
        map<Id,Integer> mapActivities = new map<Id,Integer>();
        date today = system.today();
        for(Event objEvent : [SELECT Id,ActivityDate,OwnerId,CreatedById FROM Event WHERE ActivityDate =: today])
        {
            mapActivities.put(objEvent.OwnerId,1);
            mapActivities.put(objEvent.CreatedById,1);
        }
        for(Task objTask : [SELECT Id,ActivityDate,OwnerId,CreatedById FROM Task WHERE ActivityDate =: today AND (Owner.UserRole.Name like '%Coordinator%' OR Owner.Profile.Name like '%Technical%' OR CreatedBy.UserRole.Name like '%Coordinator%' OR CreatedBy.Profile.Name like '%Technical%')])
        {
            mapActivities.put(objTask.OwnerId,1);
            mapActivities.put(objTask.CreatedById,1);
        }
        set<Id> freezeUserIds = new set<Id>();
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        String excludedUser = label.ExcludeActivityReport;
        List<String> excludedUsers = excludedUser.split(',');
        Map<Id,User> mapUsers = new map<Id,User>([SELECT Id,Name,Email 
                                                  FROM User 
                                                  WHERE IsActive=true
                                                  AND Username Not In :excludedUsers
                                                  AND (Profile.Name ='Sales User' OR Profile.Name ='Technical')]);
        for(User objUser :mapUsers.values())
        {
            if(!mapActivities.containsKey(objUser.Id))
            {
                freezeUserIds.add(objUser.Id);
                
                List<String> toEmails = new List<String>();
                toEmails.add(objUser.Email);
                String ccemail = label.User_Freeze_Notification_Mails;
                List<String> ccEmails = ccemail.split(',');
                
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(toEmails);
                email.setCcAddresses(ccEmails);
                email.setSubject(objUser.Name+' Salesforce Account is Freezed');                               
                string body = 'Hi '+objUser.Name+',<br/> Your Salesforce account access has been temporarily restricted because no activity updates were recorded today.';
                email.setHtmlBody(body);
                mails.add(email);
            }
        }
        if(!freezeUserIds.isEmpty()){
            List<userlogin> userLoginList = new List<userlogin>();
            for(userlogin objUserLogin : [SELECT Id,UserId,IsFrozen 
                                          FROM userlogin 
                                          WHERE IsFrozen=false 
                                          AND UserId =:freezeUserIds])
            {
                objUserLogin.IsFrozen = true;
                userLoginList.add(objUserLogin);
            }
            if(!userLoginList.isEMpty())
            {
                update userLoginList;
            }
        }
        if(!mails.isEmpty()){
            Messaging.sendEmail(mails);
        }
    }
}