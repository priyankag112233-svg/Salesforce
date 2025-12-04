import { LightningElement, wire, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import ContentVersion_OBJECT from '@salesforce/schema/ContentVersion';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import TYPE_FIELD from '@salesforce/schema/ContentVersion.FileType__c';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getdocList from '@salesforce/apex/FileController.getFilesList';
import uploadFile from '@salesforce/apex/FileController.uploadFile';

export default class FilesRelatedList extends NavigationMixin(LightningElement) {
    @api recordId;

    @track filesList = [];
    @track viewAllFiles = [];
    @track allFiles = [];
    @track fileType;
    @track isLoading = false;
    @track addFile = false;

    fileData;

    @wire(getObjectInfo, { objectApiName: ContentVersion_OBJECT })
    contentInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$contentInfo.data.defaultRecordTypeId',
        fieldApiName: TYPE_FIELD
    })
    typeValues;

    // Computed classes for modal
    get modalClasses() {
        return this.addFile ? 'slds-modal slds-fade-in-open' : 'slds-modal';
    }

    get modalBackdropClasses() {
        return this.addFile ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
    }

    // Load files on component init
    async connectedCallback() {
        try {
            const result = await getdocList({ recordId: this.recordId, recordlimit: 200 });
            this.allFiles = result;
            await this.processFiles(result);
        } catch (error) {
            console.error(error);
            this.showToast('Error', 'Failed to load files', 'error');
        }
    }

    // Process files and generate record URLs
    async processFiles(fileArray) {
        const filesWithUrls = await Promise.all(
            fileArray.map(async (file, index) => {
                const url = await this[NavigationMixin.GenerateUrl]({
                    type: 'standard__recordPage',
                    attributes: { recordId: file.ContentDocumentId, actionName: 'view' }
                });
                return {
                    rowNumber: index + 1,
                    Title: file.Title,
                    fileSize: file.filesize,
                    FileExtension: file.FileExtension,
                    ContentDocumentId: file.ContentDocumentId,
                    CreatedDate: file.CreatedDate,
                    LastModified: file.Lastmodified,
                    Owner: file.Owner,
                    fileType: file.filetype,
                    recordUrl: url
                };
            })
        );

        this.viewAllFiles = filesWithUrls;
        this.filesList = filesWithUrls.slice(0, 6);
        this.filesLength = filesWithUrls.length > 6 ? '6+' : filesWithUrls.length;
    }

    // Navigate to full LWC without Aura
    navigateToFullList() {
        const componentDef = {
            componentDef: "c:allFiles",
            attributes: {
                fileslist: this.viewAllFiles,
                fileslength: this.viewAllFiles.length,
                oppid: this.recordId
            }
        };
        const encodedDef = btoa(JSON.stringify(componentDef));
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: { url: '/one/one.app#' + encodedDef }
        });
    }

    // Show modal for uploading files
    openUploadModal() {
        this.addFile = true;
    }

    // Handle file selection
    handleFileSelect(event) {
        const file = event.target.files[0];
        if (!file) return;

        const reader = new FileReader();
        reader.onload = () => {
            const base64 = reader.result.split(',')[1];
            this.fileData = { filename: file.name, base64, recordId: this.recordId };
        };
        reader.readAsDataURL(file);
    }

    // Handle picklist change
    handleFileTypeChange(event) {
        this.fileType = event.detail.value;
    }

    // Validate and upload file
    async handleUpload() {
        this.isLoading = true;

        if (!this.fileType) {
            this.showToast('Error', 'Please select file type', 'error');
            this.isLoading = false;
            return;
        }

        if (!this.fileData) {
            this.showToast('Error', 'Please select file to upload', 'error');
            this.isLoading = false;
            return;
        }

        try {
            const { base64, filename, recordId } = this.fileData;
            const result = await uploadFile({ base64, filename, recordId, type: this.fileType });

            this.showToast('Success', `${filename} uploaded successfully`, 'success');

            // Reset modal and file info
            this.fileData = null;
            this.fileType = '';
            this.addFile = false;
            this.isLoading = false;

            // Refresh file lists
            this.allFiles = result;
            await this.processFiles(result);
        } catch (error) {
            console.error(error);
            this.showToast('Error', 'File upload failed', 'error');
            this.isLoading = false;
        }
    }

    // Close modal
    closeModal() {
        this.addFile = false;
    }

    // Generic toast
    showToast(title, message, variant = 'success') {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant, mode: 'dismissable' }));
    }
}