public class InActiveSAPProducts 
{
	@InvocableMethod(label='Send Product Not Synced with SAP Report')
	public static void sendReport()
    {
        try{
            Boolean productAvailable = false;
            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
            string body = '<table style="border-collapse: collapse;border-spacing: 0;width: 100%;border: 1px solid #ddd;" border="1"><tr style="background-color: #d9d7d7"><th><b>Product Name</b></th><th><b>Product Code</b></th><th><b>Product Family</b></th><th><b>Created Date</b></th></tr>';
            for(Product2 objProduct : [SELECT Id,Name,ProductCode,Family,Createddate
                                       FROM Product2 
                                       WHERE IsActive = true
                                       AND SAPItemCode__c =''
                                       AND Id In (SELECT Product2Id FROM OpportunityLineItem WHERE Opportunity.Stagename !='Closed Won' AND Opportunity.Stagename !='Closed Lost' AND Opportunity.StageName !='Cancelled' AND Opportunity.StageName !='Rescheduled')])
            {
                productAvailable = true;
                body = body+'<tr><td>'+objProduct.Name+'</td><td>'+objProduct.ProductCode+'</td><td>'+objProduct.Family+'</td><td>'+objProduct.Createddate.format('d/MM/y')+'&nbsp;'+objProduct.Createddate.format('K:mm:s a')+'</td></tr>';
            }
            body = body+'</table>';
            if(productAvailable == true){
                Map<Id,User> mapUsers = new Map<Id, User>([SELECT Id,Name,Email,DelegatedApproverId 
                                                            FROM User 
                                                            WHERE IsActive=true]);
                String toemail = label.SAPProductReport;
                List<String> toEmails = toemail.split(',');
                
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(toEmails);
                email.setSubject('Product Not Synced with SAP Report');
                
                Messaging.EmailFileAttachment attach = attachementBuilder(body);
                
                email.setFileAttachments(new Messaging.EmailFileAttachment[] { attach}); 
                string body1 = 'Hi Team,<br/><br/> Please find attached the Products which are not synced with SAP but added in opportunities.';
                email.setHtmlBody(body1);
                mails.add(email);
                Messaging.sendEmail(mails);
            }
        }catch(exception e){
            
        }
        
    }
    public static Messaging.EmailFileAttachment attachementBuilder(string body)
    {
        Messaging.EmailFileAttachment attach = new Messaging.EmailFileAttachment();
        attach.setContentType('application/pdf');
        attach.setFileName(system.now().format('d/MM/y')+' Products Not Synced with SAP Report');
        attach.setInline(true);
        attach.Body = Blob.toPDF(body);
        return attach;
    }
}