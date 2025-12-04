import { LightningElement, api, track,wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import getQuote from '@salesforce/apex/ExportQuoteasCSV.getQuote';
const FIELDS = [
    'Quote.Name',
    'Opportunity.Name',
];
export default class ExportQuoteasCSV extends LightningElement {
    @api recordId;
    @track Productsdata;
    @track error;
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS }) rec;
    exportcsv() 
	{   
        getQuote({recordId:this.recordId})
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
            if(this.recordId.startsWith('006'))
            {
                name = getFieldValue(this.rec.data, 'Opportunity.Name')+'.csv';
            }else{
                name = getFieldValue(this.rec.data, 'Quote.Name')+'.csv';
            }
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
}