import { LightningElement, wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import GetLockedAccounts from '@salesforce/apex/LockRecords.GetLockedAccounts';
const COLUMNS = [
    {
            label: 'Name',
            fieldName: 'accountLink',
            type: 'url',
            typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
            // target:Determines how the link behaves when clicked
            // '_blank': Opens the link in a new browser tab or window
            // '_self': Opens the link in the same tab (default behavior)
    }, {
            label: 'Record Type',
            fieldName: 'RecordTypeName',
    }, {
            label: 'Owner',
            fieldName: 'OwnerName',
    },{
            label: 'Last Modified Date',
            fieldName: 'LastModifiedDate',
            type: 'date',
            typeAttributes: {
                year: 'numeric',
                month: 'short',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                second: '2-digit',
                timeZoneName: 'short'
            }
    }
];
export default class LockedAccounts extends LightningElement {
    data = [];
    allAccounts = [];
    columns = COLUMNS;
    @wire(GetLockedAccounts)
    Accounts({ data, error }) {
        if (data) {
            data = JSON.parse(JSON.stringify(data));
            data.forEach(res => {
                    res.accountLink = '/' + res.Id;
                    if(res.RecordType.Name !=undefined){
                        res.RecordTypeName = res.RecordType.Name;
                    }
                    if(res.Owner.Name !=undefined){
                        res.OwnerName = res.Owner.Name;
                    }
            });
            this.data = data;
        } else if (error) {
            console.error(error);
        }
    }
    downloadCSVFile() {   
        GetLockedAccounts({recordId:this.recordId})
        .then(result => {
            //this.allAccounts = result;
            let rowEnd = '\n';
            let csvString = '';
            // this set elminates the duplicates if have any duplicate keys
            let rowData = new Set();

            result = JSON.parse(JSON.stringify(result));
            result.forEach(res => {
                    res.accountLink = '/' + res.Id;
                    if(res.RecordType.Name !=undefined){
                        res.RecordTypeName = res.RecordType.Name;
                    }
                    if(res.Owner.Name !=undefined){
                        res.OwnerName = res.Owner.Name;
                    }
            });
            this.allAccounts = result;

            // getting keys from data
            this.allAccounts.forEach(function (record) {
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
            for(let i=0; i < this.allAccounts.length; i++){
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
                        let value = this.allAccounts[i][rowKey] === undefined ? '' : this.allAccounts[i][rowKey];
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
            downloadElement.download = 'Locked Accounts.csv';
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
            this.allAccounts = undefined;
        });
    }
}