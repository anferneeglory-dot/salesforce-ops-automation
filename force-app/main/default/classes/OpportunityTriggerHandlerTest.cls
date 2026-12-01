@isTest
private class OpportunityTriggerHandlerTest {

    @testSetup
    static void setup() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        List<Opportunity> opps = new List<Opportunity>();
        for (Integer i = 0; i < 200; i++) {
            opps.add(new Opportunity(
                Name = 'Test Opp ' + i,
                AccountId = acc.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30)
            ));
        }
        insert opps;
    }

    @isTest
    static void testClosedWonCreatesFollowUpTask() {
        List<Opportunity> opps = [SELECT Id, StageName FROM Opportunity];

        Test.startTest();
        for (Opportunity opp : opps) {
            opp.StageName = 'Closed Won';
        }
        update opps;
        Test.stopTest();

        List<Task> tasks = [SELECT Id, Subject, WhatId, Priority, Status FROM Task];
        System.assertEquals(opps.size(), tasks.size(), 'One follow-up task should be created per newly won opportunity.');
        for (Task t : tasks) {
            System.assertEquals('High', t.Priority);
            System.assertEquals('Not Started', t.Status);
        }
    }

    @isTest
    static void testNonWonStageChangeCreatesNoTask() {
        List<Opportunity> opps = [SELECT Id, StageName FROM Opportunity LIMIT 50];

        Test.startTest();
        for (Opportunity opp : opps) {
            opp.StageName = 'Negotiation/Review';
        }
        update opps;
        Test.stopTest();

        List<Task> tasks = [SELECT Id FROM Task];
        System.assertEquals(0, tasks.size(), 'No follow-up task should be created for a non-won stage change.');
    }

    @isTest
    static void testAlreadyWonOpportunityUpdateCreatesNoDuplicateTask() {
        List<Opportunity> opps = [SELECT Id, StageName FROM Opportunity LIMIT 10];
        for (Opportunity opp : opps) {
            opp.StageName = 'Closed Won';
        }
        update opps;

        Test.startTest();
        List<Opportunity> wonOpps = [SELECT Id, StageName, Amount FROM Opportunity WHERE Id IN :opps];
        for (Opportunity opp : wonOpps) {
            opp.Amount = 1000;
        }
        update wonOpps;
        Test.stopTest();

        List<Task> tasks = [SELECT Id FROM Task];
        System.assertEquals(opps.size(), tasks.size(), 'Re-saving an already-won opportunity should not create another task.');
    }
}
