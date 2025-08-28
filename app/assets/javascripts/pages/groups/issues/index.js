import { mountIssuesListApp } from '~/issues/list';
import { WORKSPACE_GROUP } from '~/issues/constants';
import { initWorkItemsRoot } from '~/work_items';

mountIssuesListApp();
initWorkItemsRoot({ workspaceType: WORKSPACE_GROUP });
