public class LeadConvertAction {
	public class Request {
        @InvocableVariable(required=true)
        public Id leadId;
        
        @InvocableVariable
        public Id accountId;
        
        @InvocableVariable
        public Id contactId;
    }
    @InvocableMethod(label='Convert Lead')
    public static void convertLead(List<Request> requests) {
        List<Database.LeadConvert> leadConverts = new List<Database.LeadConvert>();
		String convertedStatus = [SELECT MasterLabel 
                                  FROM LeadStatus 
                                  WHERE IsConverted = true 
                                  LIMIT 1
                                 ].MasterLabel;
        for (Request req : requests) {
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(req.leadId);
            lc.setDoNotCreateOpportunity(true);
            lc.setConvertedStatus(convertedStatus);
            
            if (req.accountId != null) lc.setAccountId(req.accountId);
            if (req.contactId != null) lc.setContactId(req.contactId);

            leadConverts.add(lc);
        }

        // Execute conversion
        List<Database.LeadConvertResult> results = Database.convertLead(leadConverts, false);

        for (Database.LeadConvertResult res : results) {
            if (!res.isSuccess()) {
                // Throw the first error back to Flow
                Database.Error err = res.getErrors()[0];
                throw new FlowException('Lead Conversion failed: ' + err.getMessage());
            }
        }
    }
}