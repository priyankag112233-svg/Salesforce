/*
###########################################################################
# File............................: FileController
# Created by......................: Gutha Yashwanth
# Created Date....................: 29/11/2025
# Purpose.........................: Class to insert and retrieve files.
# Change Log:
# 02/03/2023 Gutha Yashwanth        Created the FileController class
###########################################################################*/

public without sharing class FileController {

    @AuraEnabled
    public static List<FileRec> uploadFile(String base64, String filename, String recordId, String type) {

        ContentVersion cv = createContentVersion(base64, filename, type);

        if (cv == null) {
            throw new AuraHandledException('File upload failed.');
        }

        createContentLink(cv, recordId);

        return getFilesList(recordId, 200);
    }

    @AuraEnabled
    public static List<FileRec> getUploadedFiles(List<Id> contentVersionIds) {

        List<FileRec> files = new List<FileRec>();

        for (ContentVersion cv : [
            SELECT Id, Title, ContentDocumentId, FileType__c,
                   CreatedDate, FileExtension, ContentSize, Owner.Name, LastModifiedDate
            FROM ContentVersion
            WHERE Id IN :contentVersionIds
            ORDER BY CreatedDate DESC
        ]) {
            files.add(new FileRec(cv));
        }

        return files;
    }

    private static ContentVersion createContentVersion(String base64, String filename, String type) {

        ContentVersion cv = new ContentVersion();

        cv.VersionData = EncodingUtil.base64Decode(base64);

        cv.PathOnClient = filename;

        cv.Title = filename.contains('.')
            ? filename.substring(0, filename.lastIndexOf('.'))
            : filename;

        cv.FileType__c = type;

        try {
            insert cv;
            return cv;
        }
        catch (Exception e) {
            throw new AuraHandledException('File upload failed: ' + e.getMessage());
        }
    }

    private static void createContentLink(ContentVersion cv, String recordId) {

        system.debug('--'+cv);
        cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
        ContentDocumentLink cdl = new ContentDocumentLink();

        cdl.LinkedEntityId = recordId;

        cdl.ContentDocumentId = cv.ContentDocumentId;  // No SOQL needed

        cdl.ShareType = 'V';

        try {
            insert cdl;
        }
        catch (Exception e) {
            throw new AuraHandledException('Error linking file: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static List<FileRec> getFilesList(String recordId, Integer recordlimit) {
        Boolean viewPOFiles = FeatureManagement.checkPermission('View_PO_Files');
        Set<Id> docIds = new Set<Id>();
        for (ContentDocumentLink cdl : [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :recordId
            LIMIT :recordlimit
        ]) {
            docIds.add(cdl.ContentDocumentId);
        }
        system.debug('--docIds'+docIds);
        List<FileRec> files = new List<FileRec>();

        if (!docIds.isEmpty()) {

            for (ContentVersion cv : [
                SELECT Id, Title, ContentDocumentId, FileType__c,
                       CreatedDate, FileExtension, ContentSize, Owner.Name, LastModifiedDate
                FROM ContentVersion
                WHERE ContentDocumentId IN :docIds
                ORDER BY CreatedDate DESC
            ]) {
                if(viewPOFiles && cv.FileType__c == 'PO' && cv.FileType__c == '')
                files.add(new FileRec(cv));
                if(cv.FileType__c != 'PO' && cv.FileType__c !='')
                files.add(new FileRec(cv));
            }
        }
        system.debug('--files'+files);
        return files;
    }

    public class FileRec {
        @AuraEnabled public String Title;
        @AuraEnabled public String filesize;
        @AuraEnabled public String FileExtension;
        @AuraEnabled public String ContentDocumentId;
        @AuraEnabled public String Owner;
        @AuraEnabled public String filetype;
        @AuraEnabled public Date CreatedDate;
        @AuraEnabled public Datetime Lastmodified;

        public FileRec(ContentVersion cv) {
            Title = cv.Title;
            filesize = cv.ContentSize != null ? FileSizeToString(cv.ContentSize) : '0 Bytes';
            FileExtension = cv.FileExtension;
            ContentDocumentId = cv.ContentDocumentId;
            CreatedDate = cv.CreatedDate != null ? cv.CreatedDate.date() : null;
            Lastmodified = cv.LastModifiedDate;
            Owner = cv.Owner != null ? cv.Owner.Name : null;
            filetype = cv.FileType__c;
        }
    }

    public static String FileSizeToString(Long bytes) {
        if (bytes < 1024) return bytes + ' Bytes';
        if (bytes < 1024 * 1024) return (bytes / 1024.0).setScale(2) + ' KB';
        if (bytes < 1024 * 1024 * 1024) return (bytes / (1024.0 * 1024)).setScale(2) + ' MB';
        return (bytes / (1024.0 * 1024 * 1024)).setScale(2) + ' GB';
    }
}