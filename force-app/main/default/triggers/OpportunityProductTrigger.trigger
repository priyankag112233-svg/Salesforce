trigger OpportunityProductTrigger on OpportunityLineItem (before insert,after insert,after update,after delete) 
{
    if(trigger.isbefore && trigger.isinsert)
    {
        OpportunityProductTriggerHandler.updateRCSalesPrice(Trigger.new);
        OpportunityProductTriggerHandler.checkSpecialProduct(Trigger.new);
    }else if(!trigger.isdelete && trigger.isafter)
    {
        OpportunityProductTriggerHandler.updateRateContractQuantity(Trigger.new);
        if(OpportunityProductTriggerHandler.stopRecurssion == true)
    	{
        	OpportunityProductTriggerHandler.updateMargins(Trigger.new);
        }
    }else if(trigger.isdelete)
    {
        OpportunityProductTriggerHandler.updateRateContractQuantity(Trigger.old);
        if(OpportunityProductTriggerHandler.stopRecurssion == true)
    	{
        	OpportunityProductTriggerHandler.updateMargins(Trigger.old);
        }
    }
}