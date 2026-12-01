import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getOpenTasks from '@salesforce/apex/OpportunityTaskController.getOpenTasks';
import completeTask from '@salesforce/apex/OpportunityTaskController.completeTask';

const COLUMNS = [
    { label: 'Subject', fieldName: 'Subject', type: 'text' },
    { label: 'Due Date', fieldName: 'ActivityDate', type: 'date' },
    { label: 'Priority', fieldName: 'Priority', type: 'text' },
    {
        type: 'button',
        typeAttributes: {
            label: 'Mark Complete',
            name: 'complete',
            variant: 'brand'
        }
    }
];

export default class OpportunityTaskPanel extends LightningElement {
    @api recordId;

    columns = COLUMNS;
    wiredTasksResult;
    tasks = [];
    isLoading = true;

    @wire(getOpenTasks, { opportunityId: '$recordId' })
    wiredTasks(result) {
        this.wiredTasksResult = result;
        this.isLoading = false;
        if (result.data) {
            this.tasks = result.data;
        } else if (result.error) {
            this.showToast('Error loading tasks', result.error.body?.message, 'error');
        }
    }

    get hasTasks() {
        return this.tasks && this.tasks.length > 0;
    }

    async handleRowAction(event) {
        const row = event.detail.row;
        try {
            await completeTask({ taskId: row.Id });
            await refreshApex(this.wiredTasksResult);
            this.showToast('Task completed', row.Subject, 'success');
        } catch (error) {
            this.showToast('Error completing task', error.body?.message, 'error');
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
