/**
 * Handles post-update automation for Opportunity records.
 * When an Opportunity transitions into the "Closed Won" stage, it creates a
 * follow-up Task for the Opportunity owner so no won deal falls through the
 * cracks on the handoff to onboarding.
 */
public with sharing class OpportunityTriggerHandler {

    private static final String CLOSED_WON_STAGE = 'Closed Won';
    private static final Integer FOLLOW_UP_DUE_DAYS = 2;

    public static void handleAfterUpdate(List<Opportunity> newOpportunities, Map<Id, Opportunity> oldOpportunityMap) {
        List<Task> followUpTasks = new List<Task>();

        for (Opportunity opp : newOpportunities) {
            Opportunity oldOpp = oldOpportunityMap.get(opp.Id);
            Boolean justWon = opp.StageName == CLOSED_WON_STAGE && oldOpp.StageName != CLOSED_WON_STAGE;

            if (justWon) {
                followUpTasks.add(buildFollowUpTask(opp));
            }
        }

        if (!followUpTasks.isEmpty()) {
            insert followUpTasks;
        }
    }

    private static Task buildFollowUpTask(Opportunity opp) {
        return new Task(
            Subject = 'Send contract & onboarding email for ' + opp.Name,
            WhatId = opp.Id,
            OwnerId = opp.OwnerId,
            ActivityDate = Date.today().addDays(FOLLOW_UP_DUE_DAYS),
            Priority = 'High',
            Status = 'Not Started',
            Description = 'Opportunity "' + opp.Name + '" was just marked Closed Won. Send the contract and kick off onboarding.'
        );
    }
}
