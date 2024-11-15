import { getValueStreamSummaryMetrics } from '~/api/analytics_api';
import { FLOW_METRICS } from '../constants';

export const resolvers = {
  Query: {
    flowMetricsCommits(_, { fullPath, ...params }) {
      const noCommitsResponse = {
        value: '-',
        identifier: FLOW_METRICS.COMMITS,
      };

      return getValueStreamSummaryMetrics(fullPath, params).then(({ data = [] }) => {
        const commits = data.filter((metric) => metric.identifier === FLOW_METRICS.COMMITS);
        return commits.length ? commits[0] : noCommitsResponse;
      });
    },
  },
};
