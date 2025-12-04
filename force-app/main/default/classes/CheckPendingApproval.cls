public class CheckPendingApproval 
{
	@InvocableMethod(label='Returns Approver Name')
	Public Static List<String> lockRecord(List<Id> recordIds)
    {
        List<String> Approver = new List<String>();
        try{
            ProcessInstanceWorkitem process = [SELECT Actor.Name,OriginalActor.Name 
                                           FROM ProcessInstanceWorkitem 
                                           WHERE ProcessInstance.TargetObjectId =:recordIds];
        	approver.add(process.Actor.Name);
        }catch(exception e){
            
        }
        return approver;
    }
    Public class ApprovalDetails
    {
        public string Approver;
    }
}