@isTest
private class OpportunityTaskControllerTest {

    @testSetup
    static void setup() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Controller Test Opp',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        insert new List<Task>{
            new Task(Subject = 'Open task', WhatId = opp.Id, Status = 'Not Started'),
            new Task(Subject = 'Completed task', WhatId = opp.Id, Status = 'Completed')
        };
    }

    @isTest
    static void testGetOpenTasksReturnsOnlyIncomplete() {
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];

        Test.startTest();
        List<Task> openTasks = OpportunityTaskController.getOpenTasks(opp.Id);
        Test.stopTest();

        System.assertEquals(1, openTasks.size(), 'Only the non-completed task should be returned.');
        System.assertEquals('Open task', openTasks[0].Subject);
    }

    @isTest
    static void testCompleteTaskMarksStatusCompleted() {
        Task openTask = [SELECT Id, Status FROM Task WHERE Subject = 'Open task' LIMIT 1];

        Test.startTest();
        OpportunityTaskController.completeTask(openTask.Id);
        Test.stopTest();

        Task refreshed = [SELECT Id, Status FROM Task WHERE Id = :openTask.Id];
        System.assertEquals('Completed', refreshed.Status);
    }
}
