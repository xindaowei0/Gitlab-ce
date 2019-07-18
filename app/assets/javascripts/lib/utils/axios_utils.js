import axios from 'axios';
import csrf from './csrf';

axios.defaults.headers.common[csrf.headerKey] = csrf.token;
// Used by Rails to check if it is a valid XHR request
axios.defaults.headers.common['X-Requested-With'] = 'XMLHttpRequest';

let activeRequests = 0;
const requestEndCallbacks = []; // Will be called when all requests finish
const requestEndCallbacksForUrl = {}; // Will be called when a request to a certain URL finishes

const onRequestEnd = function onRequestEnd(config) {
  // Running callbacks in setImmediate ensures that the response interceptor cleans up before the
  // callback is run
  const runCallback = cb => { setImmediate(cb) };

  if (config && requestEndCallbacksForUrl[config.url]) {
    requestEndCallbacksForUrl[config.url].forEach(runCallback);
    delete requestEndCallbacksForUrl[config.url];
  }

  if (activeRequests === 0) {
    requestEndCallbacks.forEach(runCallback);
    requestEndCallbacks.length = 0;
  }
};

/**
 * Registers a callback function to be run after a request to the given URL finishes.
 */
axios.waitFor = function waitFor(url, callback) {
  requestEndCallbacksForUrl[url] = requestEndCallbacksForUrl[url] || [];
  requestEndCallbacksForUrl[url].push(callback);
};

/**
 * Registers a callback function to be run after all requests have finished. If there are no requests waiting, the callback is executed immediately.
 */
axios.waitForAll = function waitForAll(callback) {
  requestEndCallbacks.push(callback);
  onRequestEnd();
};

// Maintain a global counter for active requests
// see: spec/support/wait_for_requests.rb
axios.interceptors.request.use(config => {
  window.activeVueResources = window.activeVueResources || 0;
  window.activeVueResources += 1;
  activeRequests += 1;

  return config;
});

// Remove the global counter
axios.interceptors.response.use(
  response => {
    window.activeVueResources -= 1;
    activeRequests -= 1;

    onRequestEnd(response.config);

    return response;
  },
  err => {
    window.activeVueResources -= 1;
    activeRequests -= 1;

    onRequestEnd(err.config);

    return Promise.reject(err);
  },
);

export default axios;

/**
 * @return The adapter that axios uses for dispatching requests. This may be overwritten in tests.
 *
 * @see https://github.com/axios/axios/tree/master/lib/adapters
 * @see https://github.com/ctimmerm/axios-mock-adapter/blob/v1.12.0/src/index.js#L39
 */
export const getDefaultAdapter = () => axios.defaults.adapter;
