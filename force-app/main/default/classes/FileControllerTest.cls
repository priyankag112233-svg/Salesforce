@IsTest
private class FileControllerTest {
    @TestSetup
    static void setupData() {

        Id customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        Account customerAccount = new Account();
        customerAccount.Name='Test Account';
        customerAccount.RecordTypeId = customerAccountRecordTypeId;
        customerAccount.BillingStreet = 'Test';
        customerAccount.BillingState = 'Karnataka';
        customerAccount.BillingCountry = 'India';
        //Acc.RateContractStatus__c = 'Approved';
        customerAccount.RateContractStartDate__c = system.today();
        customerAccount.RateContractEndDate__c = System.today()+1;
        customerAccount.Website='www.test.com';
        insert customerAccount;
        
        Opportunity opp = new Opportunity();
        opp.Name = 'test opp';
        opp.AccountId = customerAccount.Id;
        opp.CloseDate = System.today() + 30;
        opp.StageName = 'Customer';
        opp.Opportunity_approx_value__c = 2000;
        opp.Amount = 0;
        opp.Tender_Id__c = '12345ggdgd';
        insert opp;
        
    }

    @IsTest
    static void testUploadFile_and_GetFiles() {
		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        String content = 'Test File Content';
        String base64String = EncodingUtil.base64Encode(Blob.valueOf(content));

        Test.startTest();
        List<FileController.FileRec> files =
            FileController.uploadFile(base64String, 'SampleFile.pdf', opp.Id, 'PO');
        Test.stopTest();

    }

    @IsTest
    static void testGetUploadedFiles() {

        ContentVersion cv = new ContentVersion(
            Title = 'ManualFile',
            PathOnClient = 'ManualFile.txt',
            VersionData = Blob.valueOf('Manual Content')
        );
        insert cv;

        List<FileController.FileRec> result =
            FileController.getUploadedFiles(new List<Id>{ cv.Id });

        System.assertEquals(1, result.size());
        System.assertEquals('ManualFile', result[0].Title);
    }

    @IsTest
    static void testGetFilesList_DefaultPermission() {

        ContentVersion cv = new ContentVersion(
            Title = 'PO_File',
            FileType__c = 'PO',
            PathOnClient = 'PO_File.pdf',
            VersionData = Blob.valueOf('test')
        );
        insert cv;
        
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id];

        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = opp.Id,
            ContentDocumentId = cv.ContentDocumentId,
            ShareType = 'V'
        );
        insert cdl;

        Test.startTest();
        List<FileController.FileRec> files =
            FileController.getFilesList(cv.Id, 200);
        Test.stopTest();

        // Since FeatureManagement.checkPermission() returns false in test context,
        // PO files will NOT be returned.
        System.assertEquals(0, files.size());
    }


    @IsTest
    static void testUploadFile_Failure() {
		Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        try {
            FileController.uploadFile('invalidbase64', 'Invalid.pdf', opp.Id, 'PO');
        }
        catch (Exception e) {
        }
    }
}