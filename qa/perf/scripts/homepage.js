/* eslint-disable */

import http from 'k6/http';
import { check, sleep } from 'k6';

export let options = {
  stages: [
    { duration: '3s', target: 5 },
    { duration: '5s', target: 5 },
    { duration: '3s', target: 0 },
  ],
  thresholds: {
    http_req_duration: ['p(90)<1000'], // 90% of requests under 1000ms
    http_req_failed: ['rate<0.1'], // Error rate under 10%
  },
};

export default function () {
  const baseURL = __ENV.GITLAB_URL || 'http://gitlab.gitlab.nip.io';

  let response = http.get(`${baseURL}/`);

  check(response, {
    'status is 200': (r) => r.status === 200,
    'response time < 2000ms': (r) => r.timings.duration < 2000,
  });

  sleep(1);
}
