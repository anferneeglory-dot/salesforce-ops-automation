import { createElement } from 'lwc';
import { registerApexTestWireAdapter } from '@salesforce/sfdx-lwc-jest';
import OpportunityTaskPanel from 'c/opportunityTaskPanel';
import getOpenTasks from '@salesforce/apex/OpportunityTaskController.getOpenTasks';

const getOpenTasksAdapter = registerApexTestWireAdapter(getOpenTasks);

function flushPromises() {
    return Promise.resolve();
}

describe('c-opportunity-task-panel', () => {
    afterEach(() => {
        while (document.body.firstChild) {
            document.body.removeChild(document.body.firstChild);
        }
        jest.clearAllMocks();
    });

    it('renders a datatable row for each open task returned by Apex', async () => {
        const element = createElement('c-opportunity-task-panel', { is: OpportunityTaskPanel });
        element.recordId = '006000000000001';
        document.body.appendChild(element);

        getOpenTasksAdapter.emit([
            { Id: 'task1', Subject: 'Send contract', ActivityDate: '2026-12-03', Priority: 'High' }
        ]);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        expect(table).not.toBeNull();
        expect(table.data).toHaveLength(1);
        expect(table.data[0].Subject).toBe('Send contract');
    });

    it('shows an empty state when there are no open tasks', async () => {
        const element = createElement('c-opportunity-task-panel', { is: OpportunityTaskPanel });
        element.recordId = '006000000000001';
        document.body.appendChild(element);

        getOpenTasksAdapter.emit([]);
        await flushPromises();

        const table = element.shadowRoot.querySelector('lightning-datatable');
        const emptyState = element.shadowRoot.querySelector('div.slds-text-color_weak');
        expect(table).toBeNull();
        expect(emptyState.textContent).toContain('No open follow-up tasks');
    });
});
