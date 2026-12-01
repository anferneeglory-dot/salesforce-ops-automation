# Salesforce Opportunity Ops Automation

A small Salesforce DX project that automates the handoff from Sales to onboarding, and gives reps a quick way to track it.

## What it does

- **Apex trigger (`OpportunityTrigger` → `OpportunityTriggerHandler`)** — when an Opportunity's stage changes to **Closed Won**, it automatically creates a follow-up Task ("Send contract & onboarding email") for the Opportunity owner, due in 2 days. Bulk-safe (tested against 200 records in a single transaction) and idempotent — re-saving an already-won Opportunity does not create a duplicate Task.
- **Lightning Web Component (`opportunityTaskPanel`)** — a card on the Opportunity record page that lists open follow-up Tasks for that Opportunity via `@wire`, and lets the rep mark a Task complete inline (updates through an imperative Apex call, then refreshes the wire).
- **Apex controller (`OpportunityTaskController`)** — `@AuraEnabled` methods backing the LWC, enforcing field- and record-level security with `WITH USER_MODE` / `update as user`.

## Testing

- **Apex**: `OpportunityTriggerHandlerTest`, `OpportunityTaskControllerTest` — 100% code coverage on all three Apex classes/trigger, run against a live Developer Edition org via `sf apex run test`.
- **LWC**: Jest unit tests (`sfdx-lwc-jest`) covering the loaded, populated, and empty states of the component.

## Project structure

```
force-app/main/default/
  triggers/OpportunityTrigger.trigger
  classes/OpportunityTriggerHandler.cls        # trigger logic
  classes/OpportunityTaskController.cls        # @AuraEnabled methods for the LWC
  classes/*Test.cls                            # Apex test classes
  lwc/opportunityTaskPanel/                     # the LWC + its Jest tests
```

## Running it

```bash
sf org login web --alias devorg
sf project deploy start --target-org devorg
sf apex run test --target-org devorg --code-coverage --result-format human
npx sfdx-lwc-jest --coverage
```

Add the `opportunityTaskPanel` component to an Opportunity record page via Lightning App Builder to see it in action.
