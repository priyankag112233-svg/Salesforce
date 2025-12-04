import { LightningElement, track, api ,wire} from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import uploadProductsAccess from '@salesforce/customPermission/upload_Products';
import exportProducts from '@salesforce/customPermission/Export_Products';
import SpecialPrice from '@salesforce/customPermission/SpecialPrice';
import getOppProducts from '@salesforce/apex/UploadOpportunityProducts.getProducts';
import updateAllProductsAdded from '@salesforce/apex/UploadOpportunityProducts.updateAllProductsAdded';
import readCSV from '@salesforce/apex/UploadOpportunityProducts.readCSVFile';
const FIELDS = [
    'Opportunity.Name',
];
export default class uploadProducts extends LightningElement {
    @api recordId;
    @track error;
    @track comments='';
    @track specialPriceComments;
    @track AllProductsAdded;
    specialpriceRequested = false;
    specialpriceUpdated = false;
    modalClass = 'slds-modal slds-fade-in-open';
    modalBackdropClass = 'slds-backdrop slds-backdrop_open';
    // accepted parameters
    get acceptedFormats() {
        return ['.csv'];
    }
    get uploadProductsAccess(){
        return uploadProductsAccess;
    }
    get exportProducts(){
        return exportProducts;
    }
    get SpecialPrice(){
        return SpecialPrice;
    }
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS }) rec;
    handleUploadFinished(event) {
        // Get the list of uploaded files
        const uploadedFiles = event.detail.files;

        // calling apex class
        readCSV({idContentDocument : uploadedFiles[0].documentId})
        .then(result => {
            window.console.log('result ===> '+result);
            var message = result+" Product Codes not available";
            if(result === 'Success')
            {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success!!',
                        message: 'Opportunity Products added Successfully!!!',
                        variant: 'success',
                    }),
                );
                window.location.reload();
            }else{
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'info!!',
                        message: message,
                        variant: 'info',
                        mode: "sticky"
                    }),
                );
            }
            
        })
        .catch(error => {
            this.error = error;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error!!',
                    message: JSON.stringify(error),
                    variant: 'error',
                }),
            );     
        })
    }
    exportcsv() 
	{   
        getOppProducts({recordId:this.recordId})
        .then(result => {
            this.Productsdata = JSON.parse(result);
            this.error = undefined;
            let rowEnd = '\n';
            let csvString = '';
            // this set elminates the duplicates if have any duplicate keys
            let rowData = new Set();

            // getting keys from data
            this.Productsdata.forEach(function (record) {
                Object.keys(record).forEach(function (key) {
                    rowData.add(key);
                });
            });

            // Array.from() method returns an Array object from any object with a length property or an iterable object.
            rowData = Array.from(rowData);
            // splitting using ','
            csvString += rowData.join(',');
            csvString += rowEnd;
            // main for loop to get the data based on key value
            for(let i=0; i < this.Productsdata.length; i++){
                let colValue = 0;
                // validating keys in data
                for(let key in rowData) {
                    if(rowData.hasOwnProperty(key)) {
                        // Key value 
                        // Ex: Id, Name
                        let rowKey = rowData[key];
                        // add , after every value except the first.
                        if(colValue > 0){
                            csvString += ',';
                        }
                        // If the column is undefined, it as blank in the CSV file.
                        let value = this.Productsdata[i][rowKey] === undefined ? '' : this.Productsdata[i][rowKey];
                        csvString += '"'+ value +'"';
                        colValue++;
                    }
                }
                csvString += rowEnd;
            }
            // Creating anchor element to download
            let downloadElement = document.createElement('a');

            // This  encodeURI encodes special characters, except: , / ? : @ & = + $ # (Use encodeURIComponent() to encode these characters).
            downloadElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
            downloadElement.target = '_self';
            // CSV File Name
            var name;
            name = getFieldValue(this.rec.data, 'Opportunity.Name')+'.csv';
            downloadElement.download = name;
            // below statement is required if you are using firefox browser
            document.body.appendChild(downloadElement);
            // click() Javascript function to download CSV file
            downloadElement.click();
        })
        .catch(error => {
            this.error = error;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error while getting Accounts', 
                    message: error.message, 
                    variant: 'error'
                }),
            );
            this.Productsdata = undefined;
        });
    } 
    allProductsAdded(event) {
        updateAllProductsAdded({recordId:this.recordId,allProductsAdded:true})
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success!!',
                message: 'Opportunity Products added Successfully!!!',
                variant: 'success',
            }),
        );
    }
    specialpriceupdated(event) {
        this.specialPriceComments = true;
        this.specialpriceUpdated = true;
        this.modalClass = 'slds-modal slds-fade-in-open';
        this.modalBackdropClass = 'slds-backdrop slds-backdrop_open';
    }
    specialpriceRejected(event) {
        this.specialpriceRequested = true;
        this.specialPriceComments = true;
        this.modalClass = 'slds-modal slds-fade-in-open';
        this.modalBackdropClass = 'slds-backdrop slds-backdrop_open';
    }
    handleChange( event ) {
        this.comments = event.detail.value;
    }
    handleSave(event) {
        if(this.comments == undefined || this.comments == '')
        {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error!!',
                    message: 'Please enter Comments',
                    variant: 'error',
                }),
            );
        }else{
            updateAllProductsAdded({recordId:this.recordId,specialPrice:this.specialpriceUpdated,specialPriceRequested:this.specialpriceRequested,comments:this.comments})
            .then(result => {
                if(result != 'Success')
                {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error!!',
                            message: result,
                            variant: 'error',
                        }),
                    );
                }else
                {
                    var message;
                    if(this.specialpriceUpdated)
                    {
                        message = 'Special Price Updated Successfully!!!';
                    }
                    if(this.specialpriceRequested)
                    {
                        message = 'Special Price Requested Successfully!!!';
                    }
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success!!',
                            message: message,
                            variant: 'success',
                        }),
                    );
                }
            })
            eval("$A.get('e.force:refreshView').fire();");
            this.modalClass = 'slds-modal ';
            this.modalBackdropClass = 'slds-backdrop ';
        }
    }
    close()
    {
        eval("$A.get('e.force:refreshView').fire();");
        this.modalClass = 'slds-modal ';
        this.modalBackdropClass = 'slds-backdrop ';
    }
}