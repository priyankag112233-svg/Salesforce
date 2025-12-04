import { LightningElement, api, track } from 'lwc';
import { deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AllFiles extends LightningElement {
    @api fileslist = [];
    @api fileslength = 0;
    @api oppid;

    @track isLoading = false;

    // Delete a file
    async handleDelete(event) {
        const recordId = event.currentTarget.dataset.id;
        this.isLoading = true;
        try {
            await deleteRecord(recordId);

            // Remove the deleted record from fileslist
            this.fileslist = this.fileslist
                .filter(file => file.ContentDocumentId !== recordId)
                .map((file, index) => ({
                    ...file,
                    rowNumber: index + 1
                }));

            this.filesLength = this.fileslist.length;

            this.showToast('Success', 'File deleted successfully', 'success');
        } catch (error) {
            console.error(error);
            this.showToast('Error', error.body?.message || 'Error deleting file', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    get isFilesEmpty() {
        return !(Array.isArray(this.fileslist) && this.fileslist.length > 0);
    }

    showToast(title, message, variant = 'info') {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant,
                mode: 'dismissable'
            })
        );
    }
}