import { LightningElement, wire, api, track } from "lwc";
import GetProducts from '@salesforce/apex/RateContractController.getActiveProducts';
import saveRateContracts from '@salesforce/apex/RateContractController.saveRateContracts';
import { NavigationMixin } from 'lightning/navigation';
import { FlowNavigationFinishEvent } from "lightning/flowSupport";
const columns = [
    { label: 'Product Name', fieldName: 'Name',sortable: true },
    { label: 'Product Code', fieldName: 'ProductCode',sortable: true },
    { label: 'Product Description', fieldName: 'Description'},
    { label: 'Product Family', fieldName: 'Family',sortable: true},
];

const columns1 = [
    { label: 'Product Name', fieldName: 'Name'},
    { label: 'Product Code', fieldName: 'ProductCode'},
    { label: 'Product Family', fieldName: 'Family'},
    { label: 'Customer Transfer Price', fieldName: 'Cost_Price__c',type: 'currency',editable: true,
        typeAttributes: {
            required: true,
        }
    },
    { label: 'Distributor Transfer Price', fieldName: 'DistributorPrice__c',type: 'currency',editable: true,
        typeAttributes: {
            required: true,
        }
    },
    { label: 'SI Transfer Price', fieldName: 'SIPrice__c',type: 'currency',editable: true,
        typeAttributes: {
            required: true,
        }
    },
    { label: 'Quantity', fieldName: 'Weight__c',editable: true, required: true}
];

export default class AddSampleProducts extends NavigationMixin(LightningElement) {
    @track recordId;
    @track data = [];
    @track selectedRows = [];
    @track selectedData = [];
    @track allProducts;
    error;
    disable1 = false;
    disable2 = false;
    columns = columns;
    columns1 = columns1;
    productSelected = false;
    rowLimit =25;
    rowOffSet=0;
    searchKey;

    @api
    get recordId(){
        return this._recordId;
    }
    set recordIdVal(val){
        this._recordId = val;
    }  
    rowLimit =50;
    rowOffSet=0;
  
    connectedCallback() {
        this.loadData();
    }      
    loadData(){
        return  GetProducts({ recordId: this.recordId, searchKey: this.searchKey, limitSize: this.rowLimit , offset : this.rowOffSet })
        .then(result => {
            let updatedRecords = [...this.data, ...result];
            this.data = updatedRecords;
            this.error = undefined;
            this.allProducts = this.data;
            this.template.querySelector('[data-id="datatable"]').selectedRows = this.selectedRows;
        })
        .catch(error => {
            this.error = error;
            this.data = undefined;
        });
    }
    loadMoreData(event) {
        if(this.searchKey =='' || this.searchKey == null){
            const currentRecord = this.data;
            const { target } = event;
            target.isLoading = true;
    
            this.rowOffSet = this.rowOffSet + this.rowLimit;
            this.loadData()
                .then(()=> {
                    target.isLoading = false;
                }); 
        }
    }
    handleRowSelection(event) {
        let updatedItemsSet = new Set();
        let selectedItemsSet = new Set(this.selectedRows);
        let loadedItemsSet = new Set();
        this.data.map((ele) => {
            loadedItemsSet.add(ele.Id);
        });
        if (event.detail.selectedRows) {
            event.detail.selectedRows.map((ele) => {
                updatedItemsSet.add(ele.Id);
            });
            // Add any new items to the selectedRows list
            updatedItemsSet.forEach((Id) => {
                if (!selectedItemsSet.has(Id)) {
                    selectedItemsSet.add(Id);
                    console.log('--0--'+Id);
                }
            });
        }
        loadedItemsSet.forEach((Id) => {
            if (selectedItemsSet.has(Id) && !updatedItemsSet.has(Id)) {
                // Remove any items that were unselected.
                selectedItemsSet.delete(Id);
            }
        });
        this.selectedRows = [...selectedItemsSet];
        for(let i=0;i<this.selectedRows.length;i++){
            for(let j=0;j<this.data.length;j++){
                if(this.selectedRows.includes(this.data[j].Id) && !this.selectedData.includes(this.data[j])){
                    this.selectedData.push(this.data[j]);
                }
            }
        }
        
        this.selectedData = [...new Set(this.selectedData)];
    }
    next() {
        this.disable1 = true;
        this.disable2 = false;
        this.searchKey = '';

        const selectedSet = new Set(this.selectedRows);
        const uniqueProducts = new Map();

        this.selectedData.forEach(dataItem => {
            if (selectedSet.has(dataItem.Id) && !uniqueProducts.has(dataItem.Id)) {
                uniqueProducts.set(dataItem.Id, dataItem);
            }
        });

        this.selectedData = Array.from(uniqueProducts.values());
        
        if(this.selectedData.length > 0){
            this.productSelected = true;
        }else{
            alert('Please select products to proceed next.');
            this.disable1 = false;
            this.isLoading = false;
        } 
    }
    previous() {
        this.disable2 = true;
        this.disable1 = false;
        this.productSelected = false;
    }
    cancel() {
        const navigateFinishEvent = new FlowNavigationFinishEvent();
        this.dispatchEvent(navigateFinishEvent);
    }
    handleCellChange(event) {
        const draftValues = event.detail.draftValues;
        for (var i = 0; i < this.selectedData.length; i++){
            if(this.selectedData[i].Id === draftValues[0].Id){
                this.selectedData[i] = { ...this.selectedData[i], ...draftValues[0] };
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
        for (var i = 0; i < this.selectedData.length; i++){
            console.log('Account Number is',this.selectedData[i]);
            if (this.selectedData[i].Weight__c === null || this.selectedData[i].Cost_Price__c === null || this.selectedData[i].DistributorPrice__c === null || this.selectedData[i].SIPrice__c === null) {
                let tempRow = {};
                tempRow[ this.selectedData[i].Id ] = {
                    messages: [ 'Please Enter Customer Transfer Price, Distributor Transfer Price, SI Transfer Price & Quantity.' ],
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
            saveRateContracts({ recordId: this.recordId, lstProducts: this.selectedData })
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
                }
            });
        }
    }
    handleSearch(event) {
        this.searchKey = event.target.value.toLowerCase();
        if (this.searchKey) {
            GetProducts({ recordId: this.recordId, searchKey: this.searchKey, limitSize: this.rowLimit , offset : this.rowOffSet })
            .then(result=>{
                this.data = result;
            }) 
            .catch(error => {
                this.message = 'No Records Found';
            });
        } else {
            this.data = this.allProducts;
        }
        this.template.querySelector('[data-id="datatable"]').selectedRows = this.selectedRows;
    }
}