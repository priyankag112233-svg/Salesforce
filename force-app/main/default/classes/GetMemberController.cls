public class GetMemberController {
	@InvocableMethod(label='Convert Lead')
    public static List<Response> getMemberIds(List<Id> groupId) 
    {
        List<Response> responseList = new List<Response>();
        List<Id> memberIds = new List<Id>();
        List<String> memberEmails = new List<String>();
        for(GroupMember member : [SELECT Id,UserorGroupId,UserOrGroup.Email FROM GroupMember WHERE GroupId =:groupId AND UserOrGroup.IsActive = true])
        {
            memberIds.add(member.UserorGroupId);
            memberEmails.add(member.UserOrGroup.Email);
        }
        Response resp = new Response();
        resp.memberIds = memberIds;
        resp.memberEmails = memberEmails;
        responseList.add(resp);
        return responseList;
    }
    public class Response {
        @InvocableVariable(required=true)
        public List<Id> memberIds;
        
        @InvocableVariable
        public List<String> memberEmails;
    }
}