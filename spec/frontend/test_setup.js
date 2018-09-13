import Vue from 'vue';
import Translate from '~/vue_shared/translate';
import axios from '~/lib/utils/axios_utils';
import { initializeTestTimeout } from './helpers/timeout';

afterEach(done => {
  // give Promises a bit more time so they fail the right test
  new Promise(() => setTimeout(done, 0)); // eslint-disable-line no-new
});

process.on('unhandledRejection', value => {
  // eslint-disable-next-line no-console
  console.error(`Unhandled Promise rejection with value ${JSON.stringify(value)}`);
  process.exit(1);
});

initializeTestTimeout(300);

// fail tests for unmocked requests
beforeEach(done => {
  axios.defaults.adapter = config => {
    const error = new Error(`Unexpected unmocked request: ${JSON.stringify(config, null, 2)}`);
    error.config = config;
    done.fail(error);
    return Promise.reject(error);
  };

  done();
});

Vue.use(Translate);
