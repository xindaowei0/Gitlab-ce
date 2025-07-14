import http from 'k6/http';
import { check, sleep } from 'k6';
import { textSummary } from 'https://jslib.k6.io/k6-summary/0.0.1/index.js';

export const TTFB_THRESHOLD = 50;
export const RPS_THRESHOLD = 5;
export const TEST_NAME = 'project_merge_requests';
export const LOAD_TEST_VUS = 5;
export const LOAD_TEST_DURATION = '60s';
export const WARMUP_TEST_VUS = 2;
export const WARMUP_TEST_DURATION = '10s';

export const options = {
  scenarios: {
    warmup: {
      executor: 'constant-vus',
      vus: WARMUP_TEST_VUS,
      duration: WARMUP_TEST_DURATION,
      gracefulStop: '0s',
      tags: { scenario: 'warmup' }, // Tag these requests to filter them out
    },
    load_test: {
      executor: 'constant-vus',
      vus: LOAD_TEST_VUS,
      duration: LOAD_TEST_DURATION,
      startTime: '10s', // Start after warmup completes
      tags: { scenario: 'load_test' },
    },
  },
  thresholds: {
    // Real thresholds that won't fail the test
    'http_req_waiting{scenario:load_test}': [
      { threshold: `p(90)<${TTFB_THRESHOLD}`, abortOnFail: false }
    ],
    'http_reqs{scenario:load_test}': [
      { threshold: `rate>=${RPS_THRESHOLD}`, abortOnFail: false }
    ]
  },
};

export default function () {
  const baseUrl = __ENV.GITLAB_URL || 'https://gitlab.example.com';
  const apiVersion = __ENV.API_VERSION || 'v4';
  const projectId = __ENV.PROJECT_ID || '278964';
  const token = __ENV.GITLAB_TOKEN || '';
  
  const url = `${baseUrl}/api/${apiVersion}/projects/${projectId}/merge_requests`;
  
  const params = {
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
  };

  const res = http.get(url, params);

  check(res, {
    'status is 200': (r) => r.status === 200,
    'response time < 5000ms': (r) => r.timings.duration < 5000,
    'response has merge requests': (r) => {
      try {
        const data = JSON.parse(r.body);
        return Array.isArray(data);
      } catch (e) {
        return false;
      }
    },
  });

  console.log(`Request ${__ITER}: ${res.request.method} ${res.request.url} - Status ${res.status} - Duration ${res.timings.duration}ms`);

  sleep(1);
}