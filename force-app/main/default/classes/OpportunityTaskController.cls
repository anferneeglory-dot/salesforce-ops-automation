/**
 * @AuraEnabled server layer for the opportunityTaskPanel LWC: lists open
 * Tasks related to an Opportunity and lets the component mark one complete.
 */
public with sharing class OpportunityTaskController {

    @AuraEnabled(cacheable=true)
    public static List<Task> getOpenTasks(Id opportunityId) {
        return [
            SELECT Id, Subject, ActivityDate, Priority, Status
            FROM Task
            WHERE WhatId = :opportunityId AND Status != 'Completed'
            WITH USER_MODE
            ORDER BY ActivityDate ASC NULLS LAST
            LIMIT 50
        ];
    }

    @AuraEnabled
    public static void completeTask(Id taskId) {
        Task t = new Task(Id = taskId, Status = 'Completed');
        update as user t;
    }
}
