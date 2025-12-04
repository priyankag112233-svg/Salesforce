import { LightningElement, wire } from 'lwc';
import getOpportunities from '@salesforce/apex/LockRecords.GetLockedOpportunities';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
const COLUMNS = [
    {
            label: 'Name',
            fieldName: 'opportunityLink',
            type: 'url',
            typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
            // target:Determines how the link behaves when clicked
            // '_blank': Opens the link in a new browser tab or window
            // '_self': Opens the link in the same tab (default behavior)
    }, {
            label: 'Account',
            fieldName: 'AccountLink',
            type: 'url',
            typeAttributes: { label: { fieldName: 'AccountName' }, target: '_blank' }
    }, {
            label: 'Stage',
            fieldName: 'StageName',
    }, {
            label: 'Amount',
            fieldName: 'Amount',
            type: 'currency',
            typeAttributes: { currencyCode: 'INR' }
    },  {
            label: 'CloseDate',
            fieldName: 'CloseDate',
            type: 'date',
    },{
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
export default class ShowInactiveOpportunties extends LightningElement {
    data = [];
    columns = COLUMNS;
    @wire(getOpportunities)
    opportunities({ data, error }) {
        if (data) {
            data = JSON.parse(JSON.stringify(data));
            data.forEach(res => {
                    res.opportunityLink = '/' + res.Id;
                    if(res.AccountId !=undefined){
                        res.AccountName = res.Account.Name;
                        res.AccountLink =  '/' + res.AccountId;
                    }
                    if(res.OwnerId !=undefined){
                        res.OwnerName = res.Owner.Name;
                    }
            });
            this.data = data;
        } else if (error) {
            console.error(error);
        }
    }
    downloadCSVFile() {   
        let rowEnd = '\n';
        let csvString = '';
        // this set elminates the duplicates if have any duplicate keys
        let rowData = new Set();
 
        // getting keys from data
        this.data.forEach(function (record) {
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
        for(let i=0; i < this.data.length; i++){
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
                    let value = this.data[i][rowKey] === undefined ? '' : this.data[i][rowKey];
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
        downloadElement.download = 'Locked Opportunities.csv';
        // below statement is required if you are using firefox browser
        document.body.appendChild(downloadElement);
        // click() Javascript function to download CSV file
        downloadElement.click(); 
    }
}