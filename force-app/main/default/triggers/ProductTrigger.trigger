trigger ProductTrigger on Product2 (before insert,before update) 
{
	ProductTriggerHandler.checkRateCard(trigger.new,trigger.newmap);
    ProductTriggerHandler.checkProductCode(trigger.new,trigger.isupdate);
}