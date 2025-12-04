@isTest
public class InActiveActivityReportTest 
{
	static testMethod void testMethodCheckActiveAccounts()
    {
        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account customerAccount = new Account();
        customerAccount.Name='Test Account';
        customerAccount.RecordTypeId = customerAccountRecordTypeId;
        customerAccount.BillingStreet = 'Test';
        customerAccount.BillingState = 'Karnataka';
        customerAccount.BillingCountry = 'India';
        customerAccount.RateContractStartDate__c = system.today();
        customerAccount.RateContractEndDate__c = System.today()+1;
        customerAccount.Website='www.test.com';
        insert customerAccount;
        
        Event objEvent = new Event();
        objEvent.Subject = 'Call';
        objEvent.WhatId = customerAccount.Id;
        objEvent.StartDateTime = system.now();
        objEvent.EndDateTime = system.now();
        insert objEvent;
        
        InActiveActivityReport.checkDailyActivities();
    }
}