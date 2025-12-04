trigger QuoteTrigger on Quote (before Insert,before update) 
{
    if(QuoteLineItemTriggerHandler.stopRecurssion == true)
    {
        if(trigger.isBefore)
        {
            QuoteApexClass.checkSI(Trigger.New);
            QuoteApexClass.checkSpecialProducts(Trigger.New);
        }
    }
}