trigger OpportunityTrigger on Opportunity (before insert,before update) 
{
    if(trigger.isinsert)
    {
        OpportunityTriggerHandler.checkContact(Trigger.New);
        OpportunityTriggerHandler.checkTenderId(Trigger.New,Trigger.isUpdate);
    }
    if(trigger.isupdate && trigger.isBefore)
    {
        OpportunityTriggerHandler.checkPOFiles(Trigger.New,Trigger.Oldmap);
        OpportunityTriggerHandler.checkTenderId(Trigger.New,Trigger.isUpdate);
        OpportunityTriggerHandler.checkDocumentType(Trigger.New);
        //OpportunityTriggerHandler.checkOpportunityLocked(Trigger.New);
    }
}