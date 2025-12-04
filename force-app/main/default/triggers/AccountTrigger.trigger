trigger AccountTrigger on Account (before update) 
{
    AccountTriggerHandler.checkOwnerChange(trigger.new,trigger.oldmap);
}