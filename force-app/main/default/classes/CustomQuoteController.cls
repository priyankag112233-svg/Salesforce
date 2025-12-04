public class CustomQuoteController {
    
    public Id CurrentQuoteId {get;set;}
    public Quote quoteObj {get;set;}
    public String renderAs {get; set;}
    
    public static final string Dot_PDF='.pdf';
    public static final string Content_Type='application/pdf'; 
    public string Openpdf {get; set;}
    public string valueInWords{get;set;}
    public string DecimalInWords{get;set;}
    public string ShowInWords{get;set;}
    public string Street{get;set;}
    public string State{get;set;}
    public string Country{get;set;}
    public string PinCode{get;set;}
    public string GSTNO{get;set;}
    public string PanNo{get;set;}
    public string City{get;set;}
    public string CompanyName{get;set;}
    public string PhNo{get;set;}
    public string AccountNo{get;set;}
    public string IFSCCODE{get;set;}
    public string BankNameandBranch{get;set;}
    public string BankAddress{get;set;}
    public string TotalAmount{get;set;}
    public string TotalValue{get;set;}
    public Decimal TaxAmt{get;set;}
    public boolean showform{get;set;}
    public String ruppeeplural= 'Rupees';
    public String quoteCurrency;
    public String freight{get;set;}
    
    public List<String> st1 = new String[]{ ' ', 'One', 'Two', 'Three', 'Four', 'Five', 'Six','Seven', 'Eight', 'Nine' };
    public List<String> st2 = new String[]{ 'Hundred', 'Thousand', 'Lac', 'Crore' };
    public List<String> st3 = new String[]{ 'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen','Fifteen', 'Sixteen', 'Seventeen', 'Eighteen', 'Ninteen'};
    public List<String> st4 = new String[]{ 'Twenty', 'Thirty', 'Fourty', 'Fifty', 'Sixty', 'Seventy','Eighty', 'Ninty'};
                    
    public CustomQuoteController(ApexPages.standardController controller){
            if(controller.getId()!=NULL){
                showform=false;
                Custom_Address__c cc= Custom_Address__c.getOrgDefaults();
                Street=cc.Street__c;
                State=cc.State__c;
                City =cc.City__c;
                GSTNO= cc.GST_No__c;
                PinCode=cc.PinCode__c;
                PanNo=cc.Pan_No__c;
                CompanyName=cc.Company_Name__c;
                PhNo=cc.Phone__c;
                AccountNo=cc.Account_No__c;
                IFSCCODE= cc.IFSC_Code__c; 
                BankNameandBranch=cc.Bank_Name_Branch__c;
                BankAddress=cc.Bank_Address__c;
                CurrentQuoteId = controller.getId();
                quoteObj = [SELECT Id,QuoteNumber,CurrencyISOCode,AllItemsUnderMSP__c,PriceApprovalStatus__c, GrandTotal,Stock_Approval_Status__c,OpportunityId,Opportunity.Opportunity_Type__c,Name,recordtype.Name, Count_Of_Quotelineitems__c, Tax_value__c,Total_Value__c, Total_Amount__c, Tax,Tax_Calculation__c, Quote_Grand_Total__c, Ship_To_Distributor__c, 
                                   System_Integrator_Contact_Email__c,Distributor_Partner_Name__r.Name,Distributor_Partner_Address__c,Distributor_Partner_Phone__c,Distributor_Partner_Email__c, Distributor_Partner_Contact_Email__c, Account.Email__c,Distributor_Frieight__c,End_User_Frieght__c,SI_Freight__c,
                                   ApprovalStatus__c,GrossMargin__c,MSPMargin__c,MarginApprovalStatus__c,ShippingHandling, Grand_Total_Approval__c, Opportunity.SpecialPriceSHApprovalStatus__c,Opportunity.SpecialPriceStatus__c
                            FROM Quote
                            WHERE Id =:CurrentQuoteId];
                if(quoteObj.Opportunity.Opportunity_Type__c !='Rate Contract' && (quoteObj.Opportunity.SpecialPriceSHApprovalStatus__c != 'Approved' || (quoteObj.Opportunity.SpecialPriceStatus__c != 'Approved' && quoteObj.GrossMargin__c < 20)))
                {
                    if(quoteObj.Count_Of_Quotelineitems__c == 0 || quoteObj.Count_Of_Quotelineitems__c==null){
                        showform=true; 
                        ApexPages.Message myMsg1 = new  ApexPages.Message(ApexPages.Severity.ERROR,'Please add the quote line items in order to generate quote pdf');
                        ApexPages.addMessage(myMsg1); 
                    }else if(quoteObj.Opportunity.Opportunity_Type__c == 'Stock' && quoteObj.Opportunity.Opportunity_Type__c != 'Rate Contract' && quoteObj.Stock_Approval_Status__c !='Approved'){
                        showform=true;
                        ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,'An Approval is required to create the Quote. Please get it Approved.');
                        ApexPages.addMessage(myMsg); 
                    }else if(quoteObj.Opportunity.Opportunity_Type__c != 'Stock' && quoteObj.Opportunity.Opportunity_Type__c != 'Rate Contract' && quoteObj.GrandTotal < 500000 && quoteObj.AllItemsUnderMSP__c == true && ((quoteObj.ApprovalStatus__c !='Approved' && quoteObj.ApprovalStatus__c !='Not Submitted') || (quoteObj.MarginApprovalStatus__c !='Approved' && quoteObj.MarginApprovalStatus__c !='Not Submitted'))){
                        showform=true;
                        ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,'An Approval is required to create the Quote. Please get it Approved.');
                        ApexPages.addMessage(myMsg); 
                    }else if(quoteObj.Opportunity.Opportunity_Type__c != 'Stock' && quoteObj.Opportunity.Opportunity_Type__c != 'Rate Contract' && quoteObj.GrandTotal > 500000 && quoteObj.GrossMargin__c > 30 && (quoteObj.ApprovalStatus__c !='Approved' && quoteObj.ApprovalStatus__c !='Not Submitted')){
                        showform=true;
                        ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,'An Approval is required to create the Quote. Please get it Approved.');
                        ApexPages.addMessage(myMsg); 
                    }else if(quoteObj.Opportunity.Opportunity_Type__c != 'Stock' && quoteObj.Opportunity.Opportunity_Type__c != 'Rate Contract' && quoteObj.GrandTotal > 500000 && quoteObj.GrossMargin__c < 30 && quoteObj.GrossMargin__c > 20 && ((quoteObj.MarginApprovalStatus__c !='Approved' && quoteObj.MarginApprovalStatus__c !='Not Submitted') || (quoteObj.ApprovalStatus__c !='Approved' && quoteObj.ApprovalStatus__c !='Not Submitted'))){
                        showform=true;
                        ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,'An Approval is required to create the Quote. Please get it Approved.');
                        ApexPages.addMessage(myMsg); 
                    }else if(quoteObj.Opportunity.Opportunity_Type__c != 'Stock' && quoteObj.Opportunity.Opportunity_Type__c != 'Rate Contract' && quoteObj.GrandTotal > 500000 && quoteObj.GrossMargin__c < 20 && ((quoteObj.PriceApprovalStatus__c !='Approved' && quoteObj.PriceApprovalStatus__c !='Not Submitted') || (quoteObj.MarginApprovalStatus__c !='Approved' && quoteObj.MarginApprovalStatus__c !='Not Submitted') || (quoteObj.ApprovalStatus__c !='Approved' && quoteObj.ApprovalStatus__c !='Not Submitted'))){
                        showform=true;
                        ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,'An Approval is required to create the Quote. Please get it Approved.');
                        ApexPages.addMessage(myMsg); 
                    }                   
                }
                
                if(showform==false){
                    if(quoteObj.recordtype.Name== 'End Customer'){
                        Openpdf= 'EndUserTemplate';
                    }else if(quoteObj.recordtype.Name== 'Quote Prepared for Partner'){
                        Openpdf= 'PartnerSITemplate';
                    }else if(quoteObj.recordtype.Name== 'Distributor'){
                        Openpdf= 'DistributorTemplate';
                    }else{
                        Openpdf='';
                    }
                    
                    if (!String.isBlank(quoteObj.Distributor_Frieight__c)) {
                        freight = quoteObj.Distributor_Frieight__c;
                    }else if(!String.isBlank(quoteObj.End_User_Frieght__c)){
                        freight = quoteObj.End_User_Frieght__c;
                    }else if(!String.isBlank(quoteObj.SI_Freight__c)){
						freight = quoteObj.SI_Freight__c;
                    }
                    Decimal Num = quoteObj.Total_Value__c;
                    if(Num!= null && Num < 1000000000){
                        Integer BeforeDecimal= Integer.valueOf(String.ValueOf(Num).substringBefore('.'));
                        Integer AfterDecimal= Integer.valueOf(String.ValueOf(Num).substringAfter('.'));
                        
                        if(BeforeDecimal!= null){
                            convert(BeforeDecimal); 
                        }
                        
                        if(AfterDecimal!= null){
                            convertDecimal(AfterDecimal); 
                        }
                        if(quoteObj.CurrencyISOCode == 'INR')
                        {
							if(BeforeDecimal== 0 && AfterDecimal == 00){
                                ShowInWords= 'Zero Rupees Zero Paise';
                            }else if(BeforeDecimal== 0 && AfterDecimal != 00){
                                ShowInWords= 'Zero Rupees '+DecimalInWords+' Paise';
                            }else if(BeforeDecimal!=0 && AfterDecimal == 00){
                                ShowInWords= valueInWords+' '+ruppeeplural+' Zero Paise';
                            }else if(BeforeDecimal!= 0 && AfterDecimal !=00 && BeforeDecimal!=  null && AfterDecimal!= null){
                                ShowInWords= valueInWords+' '+ruppeeplural+' '+DecimalInWords+' Paise';
                            }                            
                        }else if(quoteObj.CurrencyISOCode == 'AED')
                        {
                            if(BeforeDecimal== 0 && AfterDecimal == 00){
                                ShowInWords= 'Zero Dirhams Zero Fils';
                            }else if(BeforeDecimal== 0 && AfterDecimal != 00){
                                ShowInWords= 'Zero Dirhams '+DecimalInWords+' Fils';
                            }else if(BeforeDecimal!=0 && AfterDecimal == 00){
                                ShowInWords= valueInWords+' Dirhams Zero Fils';
                            }else if(BeforeDecimal!= 0 && AfterDecimal !=00 && BeforeDecimal!=  null && AfterDecimal!= null){
                                ShowInWords= valueInWords+' Dirhams '+DecimalInWords+' Fils';
                            }   
                        }else if(quoteObj.CurrencyISOCode == 'USD')
                        {
                            if(BeforeDecimal== 0 && AfterDecimal == 00){
                                ShowInWords= 'Zero US Dollars  Zero Cents';
                            }else if(BeforeDecimal== 0 && AfterDecimal != 00){
                                ShowInWords= 'Zero US Dollars '+DecimalInWords+' Cents';
                            }else if(BeforeDecimal!=0 && AfterDecimal == 00){
                                ShowInWords= valueInWords+' US Dollars Zero Cents';
                            }else if(BeforeDecimal!= 0 && AfterDecimal !=00 && BeforeDecimal!=  null && AfterDecimal!= null){
                                ShowInWords= valueInWords+' US Dollars '+DecimalInWords+' Cents';
                            }   
                        }
                    }
                }
            }
        }
    public Boolean getShowPrintLink() {
        return ( (renderAs == null) || ( ! renderAs.startsWith('PDF')) );
    }
    
    public PageReference print() {
        renderAs = 'PDF';
        PageReference pageRef;
        try{
            PageReference pdfPage = Page.CustomQuote;
            Attachment attach = new Attachment();
            Blob pdfBlob;
            try {
                pdfBlob = pdfPage.getContentAsPDF();
            }catch (VisualforceException e) {
                pdfBlob = Blob.valueOf('Some Text');
            } 
            
            attach.parentId = CurrentQuoteId;
            String attachmentname='';
            if(quoteObj.recordtype.Name== 'End Customer'){
                attachmentname='Customer Template';
            }else if(quoteObj.recordtype.Name== 'Quote Prepared for Partner'){
                attachmentname = 'Partner Template';
            }else if(quoteObj.recordtype.Name== 'Distributor'){
                attachmentname='Distributor Template'; 
            }
            attach.Name = attachmentname + Dot_PDF;
            attach.body = pdfBlob;
            insert attach; 
            Opportunity opp = New opportunity(Id=quoteObj.OpportunityId,QuotePDFCreated__c = true);
            update opp;
            pageRef = new PageReference('/apex/QuotePdfMessage?resMessage=PDF was saved successfully to quote.'+'&Id='+CurrentQuoteId+'&msgtype=success'+'&showtitle=Success'); 
        }catch(Exception e){  
            pageRef = new PageReference('/apex/QuotePdfMessage?resMessage='+e.getMessage()+'&Id='+CurrentQuoteId+'&msgtype=error'+'&showtitle=Error!'); 
        }
        return pageRef;
    } 
    public PageReference cancel() {
        PageReference pageRef = new PageReference('/'+CurrentQuoteId);
        pageRef.setRedirect(true);
        return pageRef;  
    }
    
    public String convert(Integer number1) {
        Integer n = 1;
        Integer word;
        valueInWords = '';
        while (number1 != 0)
        {
            
            if(n==1)
            {
                word = Math.mod(number1, 100);
                pass(word);
                
                if (number1 > 100 && Math.mod(number1, 100) != 0) {
                    //show('and ');
                }
                number1 /= 100;
            }
            
            else if (n==2)
            {
                word = Math.mod(number1,10);
                if (word != 0) {
                    show(' ');
                    show(st2[0]);
                    show(' ');
                    pass(word);
                }
                number1 /= 10;
            }
            
            else if (n==3)
            {            word = Math.mod(number1, 100);
             if (word != 0) {
                 show(' ');
                 show(st2[1]);
                 show(' ');
                 pass(word);
             }
             number1 /= 100;
            }
            
            else if (n==4)
            {            word = Math.mod(number1, 100);
             if (word != 0) {
                 show(' ');
                 show(st2[2]);
                 show(' ');
                 pass(word);
             }
             number1 /= 100;
            }
            else if(n==5)
            {            word = Math.mod(number1, 100);
             if (word != 0) {
                 show(' ');
                 show(st2[3]);
                 show(' ');
                 pass(word);
             }
             number1 /= 100;
            }
            
            n++;
        }
        return valueInWords;
        
    }
    
    public void pass(integer number1) {
        integer word, q;
        if (number1 < 10) {
            show(st1[number1]);
        }
        if (number1 > 9 && number1 < 20) {
            show(st3[number1 - 10]);
        }
        if (number1 > 19) {
            word = Math.mod(number1, 10);
            if (word == 0) {
                q = number1 / 10;
                show(st4[q - 2]);
            } else {
                q = number1 / 10;
                show(st1[word]);
                show(' ');
                show(st4[q - 2]);
            }
        }
    }


    public void show(String s) {
        String st;
        st = valueInWords;
        valueInWords = s;
        valueInWords += st;
    }
    
    public String convertDecimal(Integer number1) {
        Integer n = 1;
        Integer word;
        DecimalInWords = '';
        if(number1==0){
            DecimalInWords='0';
        }
        while (number1 != 0)
        {
            
            if(n==1)
            {
                word = Math.mod(number1, 100);
                passthevalue(word);
                
                if (number1 > 100 && Math.mod(number1, 100) != 0) {
                    //show('and ');
                }
                number1 /= 100;
            }
            
            else if (n==2)
            {
                word = Math.mod(number1,10);
                if (word != 0) {
                    showValue(' ');
                    showValue(st2[0]);
                    showValue(' ');
                    passthevalue(word);
                }
                number1 /= 10;
            }
            
            else if (n==3)
            {            
                word = Math.mod(number1, 100);
                if (word != 0) {
                    showValue(' ');
                    showValue(st2[1]);
                    showValue(' ');
                    passthevalue(word);
                }
                number1 /= 100;
            }
            
            else if (n==4)
            {            
                word = Math.mod(number1, 100);
                if (word != 0) {
                    showValue(' ');
                    showValue(st2[2]);
                    showValue(' ');
                    passthevalue(word);
                }
                number1 /= 100;
            }
            else if(n==5)
            {           
                word = Math.mod(number1, 100);
                if (word != 0) {
                    showValue(' ');
                    showValue(st2[3]);
                    showValue(' ');
                    passthevalue(word);
             }
             number1 /= 100;
            }
            
            n++;
        }
        return DecimalInWords;
        
    }
    
    public void passthevalue(integer number1) {
        integer word, q;
        if (number1 < 10) {
            showValue(st1[number1]);
        }
        if (number1 > 9 && number1 < 20) {
            showValue(st3[number1 - 10]);
        }
        if (number1 > 19) {
            word = Math.mod(number1, 10);
            if (word == 0) {
                q = number1 / 10;
                showValue(st4[q - 2]);
            } else {
                q = number1 / 10;
                showValue(st1[word]);
                showValue(' ');
                showValue(st4[q - 2]);
            }
        }
    }
    
    public void showValue(String s) {
        String st;
        st = DecimalInWords;
        DecimalInWords = s;
        DecimalInWords += st;
    }
}