/* eslint-disable */

import http from 'k6/http';
import { check, sleep } from 'k6';

export let options = {
  stages: [
    { duration: '3s', target: 3 },
    { duration: '5s', target: 3 },
    { duration: '3s', target: 0 },
  ],
  thresholds: {
    http_req_duration: ['p(95)<3000'],
    http_req_failed: ['rate<0.1'],
  },
};

export function setup() {
  const baseURL = __ENV.GITLAB_URL || 'http://gitlab.gitlab.nip.io';
  const adminToken = __ENV.ADMIN_TOKEN;

  if (!adminToken) {
    throw new Error('ADMIN_TOKEN environment variable is required');
  }

  // Create a test project and MR for testing
  const headers = {
    Authorization: `Bearer ${adminToken}`,
    'Content-Type': 'application/json',
  };

  // Create project
  const projectPayload = {
    name: 'perf-test-project',
    visibility: 'private',
    initialize_with_readme: true,
  };

  let projectResponse = http.post(`${baseURL}/api/v4/projects`, JSON.stringify(projectPayload), {
    headers,
  });

  if (projectResponse.status !== 201) {
    console.log('Project creation failed, might already exist');
    // Try to find existing project
    const projectsResponse = http.get(`${baseURL}/api/v4/projects?search=perf-test-project`, {
      headers,
    });

    if (projectsResponse.status === 200) {
      const projects = JSON.parse(projectsResponse.body);
      if (projects.length > 0) {
        projectResponse = { body: JSON.stringify(projects[0]) };
      }
    }
  }

  const project = JSON.parse(projectResponse.body);

  // Create a branch and MR for testing
  const branchPayload = {
    branch: 'perf-test-branch',
    ref: 'main',
  };

  http.post(
    `${baseURL}/api/v4/projects/${project.id}/repository/branches`,
    JSON.stringify(branchPayload),
    { headers },
  );

  // Create a test file to generate diff
  const filePayload = {
    branch: 'perf-test-branch',
    content: 'console.log("Performance test file");',
    commit_message: 'Add performance test file',
  };

  http.post(
    `${baseURL}/api/v4/projects/${project.id}/repository/files/test.js`,
    JSON.stringify(filePayload),
    { headers },
  );

  // Create MR
  const mrPayload = {
    source_branch: 'perf-test-branch',
    target_branch: 'main',
    title: 'Performance Test MR',
  };

  const mrResponse = http.post(
    `${baseURL}/api/v4/projects/${project.id}/merge_requests`,
    JSON.stringify(mrPayload),
    { headers },
  );

  const mr = JSON.parse(mrResponse.body);

  return {
    baseURL,
    adminToken,
    projectId: project.id,
    mrIid: mr.iid,
  };
}

export default function (data) {
  const headers = {
    Authorization: `Bearer ${data.adminToken}`,
  };

  // Test problematic MR endpoints
  const endpoints = [
    `/api/v4/projects/${data.projectId}/merge_requests/${data.mrIid}`,
    `/api/v4/projects/${data.projectId}/merge_requests/${data.mrIid}/diffs`,
  ];

  endpoints.forEach((endpoint) => {
    const response = http.get(`${data.baseURL}${endpoint}`, { headers });

    check(response, {
      [`${endpoint} status is 200`]: (r) => r.status === 200,
      [`${endpoint} response time < 3000ms`]: (r) => r.timings.duration < 3000,
    });
  });

  sleep(2);
}

export function teardown(data) {
  // Cleanup: Delete the test project
  const headers = {
    Authorization: `Bearer ${data.adminToken}`,
  };

  http.del(`${data.baseURL}/api/v4/projects/${data.projectId}`, { headers });
}
