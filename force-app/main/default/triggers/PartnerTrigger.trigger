trigger PartnerTrigger on Partner__c (before insert,before update) 
{
	PartnerTriggerHandler.checkContact(trigger.new);
}