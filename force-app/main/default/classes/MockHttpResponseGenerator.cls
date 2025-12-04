@isTest
global class MockHttpResponseGenerator implements HttpCalloutMock 
{
    global string resbody;
    global integer statuscode;
    global MockHttpResponseGenerator(integer status,string body)
    {
        resbody = body;
        statuscode = status;
    }
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) 
    {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setbody(resbody);
        res.setStatusCode(statuscode);
        return res;
    }
}