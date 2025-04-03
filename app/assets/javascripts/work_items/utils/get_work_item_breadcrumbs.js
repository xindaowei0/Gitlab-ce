import { s__, __ } from '~/locale';
import { ROUTES, WORK_ITEM_TYPE_ENUM_EPIC } from '../constants';

/**
 * Computes breadcrumb items for work items based on the current route and feature flags
 * @param {Object} params - The parameters needed to compute breadcrumbs
 * @param {string} params.routeName - The current route name
 * @param {Object} params.routeParams - The current route parameters
 * @param {Object} params.routePath - The current route path
 * @param {Object} params.glFeatures - GitLab feature flags
 * @param {string} params.workItemType - The type of work item
 * @param {string} params.listPath - The path to the list view
 * @param {boolean} params.isGroup - Whether this is a group context
 * @returns {Array} Array of breadcrumb items
 */
export const getWorkItemBreadcrumbs = ({
  routeName,
  routeParams,
  routePath,
  glFeatures,
  workItemType,
  listPath,
  isGroup,
}) => {
  const BREADCRUMB_LABELS = {
    workItemList: s__('WorkItem|Work items'),
    new: s__('WorkItem|New'),
  };

  const isWorkItemOnly = glFeatures.workItemPlanningView;
  const isEpicsList = workItemType === WORK_ITEM_TYPE_ENUM_EPIC;
  const issueAsWorkItem =
    !isGroup &&
    (glFeatures.workItemViewForIssues ||
      (glFeatures.workItemsViewPreference && gon.current_user_use_work_items_view)) &&
    glFeatures.workItemsAlpha;

  const listName = (() => {
    if (isWorkItemOnly) {
      return s__('WorkItem|Work items');
    }

    if (isEpicsList) {
      return __('Epics');
    }

    return isGroup ? s__('WorkItem|Work items') : __('Issues');
  })();

  const indexCrumb = {
    text: listName,
  };

  if (isWorkItemOnly || glFeatures.workItemEpicsList || issueAsWorkItem) {
    indexCrumb.href = listPath;
  } else {
    indexCrumb.href = listPath;
  }

  const crumbs = [indexCrumb];

  if (routeName === ROUTES.new) {
    crumbs.push({
      text: BREADCRUMB_LABELS[ROUTES.new],
      to: ROUTES.new,
    });
  }

  if (routeName === ROUTES.workItem) {
    crumbs.push({
      text: `#${routeParams.iid}`,
      to: routePath,
    });
  }

  return crumbs;
};
