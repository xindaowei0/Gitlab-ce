import { set } from 'lodash';
import { produce } from 'immer';
import { findWidget } from '~/issues/list/utils';
import { pikadayToString } from '~/lib/utils/datetime_utility';
import { newWorkItemFullPath } from '../utils';
import {
  WIDGET_TYPE_ASSIGNEES,
  WIDGET_TYPE_COLOR,
  WIDGET_TYPE_ROLLEDUP_DATES,
  WIDGET_TYPE_LABELS,
  WIDGET_TYPE_HEALTH_STATUS,
  WIDGET_TYPE_DESCRIPTION,
  NEW_WORK_ITEM_IID,
} from '../constants';
import workItemByIidQuery from './work_item_by_iid.query.graphql';

const updateWidget = (data, draftData, widgetType, nodePath) => {
  if (!data) return;

  const widget = findWidget(widgetType, draftData.workspace.workItem);
  set(widget, nodePath, data);
};

const updateRolledUpDatesWidget = (draftData, rolledUpDates) => {
  if (!rolledUpDates) return;

  const dueDateFixed = rolledUpDates.dueDateFixed
    ? pikadayToString(rolledUpDates.dueDateFixed)
    : null;
  const startDateFixed = rolledUpDates.startDateFixed
    ? pikadayToString(rolledUpDates.startDateFixed)
    : null;

  const widget = findWidget(WIDGET_TYPE_ROLLEDUP_DATES, draftData.workspace.workItem);
  Object.assign(widget, {
    dueDate: dueDateFixed,
    dueDateFixed,
    dueDateIsFixed: rolledUpDates.dueDateIsFixed,
    startDate: startDateFixed,
    startDateFixed,
    startDateIsFixed: rolledUpDates.startDateIsFixed,
    __typename: 'WorkItemWidgetRolledupDates',
  });
};

export const updateNewWorkItemCache = (input, cache) => {
  const {
    healthStatus,
    fullPath,
    workItemType,
    assignees,
    color,
    title,
    description,
    confidential,
    labels,
    rolledUpDates,
  } = input;

  const query = workItemByIidQuery;
  const variables = {
    fullPath: newWorkItemFullPath(fullPath, workItemType),
    iid: NEW_WORK_ITEM_IID,
  };

  cache.updateQuery({ query, variables }, (sourceData) =>
    produce(sourceData, (draftData) => {
      const widgetUpdates = [
        [healthStatus, WIDGET_TYPE_HEALTH_STATUS, 'healthStatus'],
        [assignees, WIDGET_TYPE_ASSIGNEES, 'assignees.nodes'],
        [labels, WIDGET_TYPE_LABELS, 'labels.nodes'],
        [color, WIDGET_TYPE_COLOR, 'color'],
        [description, WIDGET_TYPE_DESCRIPTION, 'description'],
      ];

      widgetUpdates.forEach(([data, type, updateNodeFn]) => {
        updateWidget(data, draftData, type, updateNodeFn);
      });

      updateRolledUpDatesWidget(draftData, rolledUpDates);

      if (title) draftData.workspace.workItem.title = title;
      if (confidential !== undefined) draftData.workspace.workItem.confidential = confidential;
    }),
  );
};
