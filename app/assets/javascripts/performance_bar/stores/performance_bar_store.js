import _ from 'underscore';

export default class PerformanceBarStore {
  constructor() {
    this.requests = [];
  }

  addRequest(requestId, requestUrl, requestDetails) {
    if (!this.findRequest(requestId)) {
      this.requests.push({
        id: requestId,
        url: requestUrl,
        details: requestDetails,
      });
    }

    return this.requests;
  }

  findRequest(requestId) {
    return this.requests.find(request => request.id === requestId);
  }

  addRequestDetails(requestId, requestDetails) {
    const request = this.findRequest(requestId);

    request.details = requestDetails;
    request.warnings = this.warningsForRequest(requestDetails);

    return request;
  }

  warningsForRequest(requestDetails) {
    const thresholds = {
      gitaly: {
        calls: 10,
        duration: 100
      },
      pg: {
        calls: 100,
        duration: 500
      }
    };

    return _.chain(thresholds).
      map(function(metrics, service) {
        return _.map(metrics, function(threshold, metric) {
          const actual = parseInt(requestDetails[service][metric]);

          if (actual > threshold) {
            return `${actual} ${service} ${metric} (over ${threshold})`;
          }
        });
      }).
      flatten().
      filter().
      value();
  }

  requestsWithDetails() {
    return this.requests.filter(request => request.details);
  }

  canTrackRequest(requestUrl) {
    return this.requests.filter(request => request.url === requestUrl).length < 2;
  }
}
