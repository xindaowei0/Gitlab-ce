import { queryToObject, updateHistory, mergeUrlParams } from '~/lib/utils/url_utility';
import { DATE_RANGE_DEFAULT } from './constants';

const PARAM_KEY_SOURCE = 'source';
const PARAM_KEY_BRANCH = 'branch';
const PARAM_KEY_DATE_RANGE = 'range';

export const updateQueryHistory = (params) => {
  const { source, branch, dateRange } = params;
  const query = {
    [PARAM_KEY_SOURCE]: source,
    [PARAM_KEY_BRANCH]: branch,
    [PARAM_KEY_DATE_RANGE]: dateRange === DATE_RANGE_DEFAULT ? null : dateRange,
  };
  updateHistory({
    url: mergeUrlParams(query, window.location.href, { sort: true }),
  });
};

export const paramsFromQuery = (searchString = window.location.search) => {
  const query = queryToObject(searchString);
  return {
    source: query[PARAM_KEY_SOURCE],
    branch: query[PARAM_KEY_BRANCH],
    dateRange: query[PARAM_KEY_DATE_RANGE],
  };
};
