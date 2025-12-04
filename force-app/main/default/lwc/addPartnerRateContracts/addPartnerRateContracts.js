import { LightningElement, api, track } from "lwc";
import GetRCProducts from '@salesforce/apex/RateContractController.getPartnerRCProducts';
import saveRateContracts from '@salesforce/apex/RateContractController.savePartnerRateContracts';
import { NavigationMixin } from 'lightning/navigation';
import { FlowNavigationFinishEvent } from "lightning/flowSupport";
const columns = [
    { label: 'Product Name', fieldName: 'ProductName__c'},
    { label: 'Product Code', fieldName: 'ProductCode__c'},
    { label: 'Customer Transfer Price', fieldName: 'CustomerTransferPrice__c',type: 'currency',editable: false},
    { label: 'Partner/Distributor Price', fieldName: 'DistributorTransferPrice__c',type: 'currency',editable: true,
        typeAttributes: {
            required: true,
        }
    },
];

export default class AddPartnerRateContracts extends NavigationMixin(LightningElement) {
    @track recordId;
    @track data = [];
    error;
    disable1 = false;
    disable2 = false;
    columns = columns;

    @api
    get recordId(){
        return this._recordId;
    }
    set recordIdVal(val){
        this._recordId = val;
    } 
    connectedCallback() {
        this.loadData();
    }      
    loadData(){
        return  GetRCProducts({ recordId: this.recordId})
        .then(result => {
            let updatedRecords = [...this.data, ...result];
            this.data = updatedRecords;
            //alert('--'+JSON.stringify(this.data));
        })
        .catch(error => {
            this.error = error;
            this.data = undefined;
        });
    }
    cancel() {
        const navigateFinishEvent = new FlowNavigationFinishEvent();
        this.dispatchEvent(navigateFinishEvent);
    }
    handleCellChange(event) {
        const draftValues = event.detail.draftValues;
        for (var i = 0; i < this.data.length; i++){
            if(this.data[i].Id === draftValues[0].Id){
                this.data[i] = { ...this.data[i], ...draftValues[0] };
                break;
            }
        }
        for (var i = 0; i < this.data.length; i++){
            if(this.data[i].Id === draftValues[0].Id){
                this.data[i] = { ...this.data[i], ...draftValues[0] };
                break;
            }
        }
    }
    save(){
        this.disable2 = true;
        var hasErrors = false;
        for (var i = 0; i < this.data.length; i++){
            console.log('Account Number is',this.data[i]);
            if (this.data[i].DistributorTransferPrice__c === undefined || this.data[i].DistributorTransferPrice__c === null) {
                let tempRow = {};
                tempRow[ this.data[i].Id ] = {
                    messages: [ 'Please Enter  Partner/Distributor Price.' ],
                    fieldNames: [ 'DistributorPrice__c'],
                    title: 'We hit a snag.'
                };
                this.errors = {
                    rows: tempRow
                }
                hasErrors = true
                break;
            }
        }
        if (hasErrors) {
            this.disable2 = false;
        }else{
            saveRateContracts({ recordId: this.recordId, lstRCProducts: this.data })
            .then(result=>{
                alert('Products added to RC Successfully!.');
                const navigateFinishEvent = new FlowNavigationFinishEvent();
                this.dispatchEvent(navigateFinishEvent);
            }) 
            .catch(error => {
                let message = 'Unknown error';
                if (Array.isArray(error.body)) {
                    message = error.body.map(e => e.message).join(', ');
                } else if (typeof error.body.message === 'string') {
                    message = error.body.message;
                    alert(message);
                    this.disable2 = false;
                }
            });
        }
    }
}