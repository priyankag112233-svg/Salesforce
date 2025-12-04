trigger QuoteLineItemTrigger on QuoteLineItem (after insert,after update) 
{
    if(QuoteLineItemTriggerHandler.stopRecurssion == true)
    {
        QuoteLineItemTriggerHandler.updateMargins(Trigger.New);
    }
}