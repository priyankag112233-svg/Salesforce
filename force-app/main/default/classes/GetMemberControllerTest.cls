@isTest
public class GetMemberControllerTest {

    @testSetup
    static void setupData() {
        // Create test users
        User activeUser1 = new User(
            FirstName = 'Active',
            LastName = 'User1',
            Email = 'active1@test.com',
            Username = 'active1@test.com' + System.currentTimeMillis(),
            Alias = 'act1',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id
        );
        insert activeUser1;

        User activeUser2 = new User(
            FirstName = 'Active',
            LastName = 'User2',
            Email = 'active2@test.com',
            Username = 'active2@test.com' + System.currentTimeMillis(),
            Alias = 'act2',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id
        );
        insert activeUser2;

        // Create a Public Group
        Group testGroup = new Group(
            Name = 'Test Group',
            Type = 'Regular'
        );
        insert testGroup;

        // Add users to the group
        List<GroupMember> groupMembers = new List<GroupMember>{
            new GroupMember(GroupId = testGroup.Id, UserOrGroupId = activeUser1.Id),
            new GroupMember(GroupId = testGroup.Id, UserOrGroupId = activeUser2.Id)
        };
        insert groupMembers;
    }

    @isTest
    static void testGetMemberIds() {
        // Get the test group Id
        Id groupId = [SELECT Id FROM Group WHERE Name = 'Test Group' LIMIT 1].Id;

        Test.startTest();
        List<Id> groupIds = new List<Id>{ groupId };
        List<GetMemberController.Response> results = GetMemberController.getMemberIds(groupIds);
        Test.stopTest();

        // Validate the results
        System.assertNotEquals(0, results.size(), 'Response should not be empty');
        GetMemberController.Response resp = results[0];
        System.assertNotEquals(0, resp.memberIds.size(), 'Member Ids should not be empty');
        System.assertNotEquals(0, resp.memberEmails.size(), 'Member Emails should not be empty');
        System.assertEquals(resp.memberIds.size(), resp.memberEmails.size(), 'Ids and Emails count should match');
    }

    @isTest
    static void testEmptyGroup() {
        // Create a group without members
        Group emptyGroup = new Group(Name = 'Empty Group', Type = 'Regular');
        insert emptyGroup;

        Test.startTest();
        List<GetMemberController.Response> results = GetMemberController.getMemberIds(new List<Id>{ emptyGroup.Id });
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return one response');
        System.assertEquals(0, results[0].memberIds.size(), 'No members expected');
        System.assertEquals(0, results[0].memberEmails.size(), 'No emails expected');
    }
}