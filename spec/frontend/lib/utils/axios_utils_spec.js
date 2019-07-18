import AxiosMockAdapter from 'axios-mock-adapter';

import axios from '~/lib/utils/axios_utils';

describe('axios_utils', () => {
  describe('waitForAll', () => {
    let mock;

    beforeEach(() => {
      mock = new AxiosMockAdapter(axios);
      mock.onAny('/ok').reply(200);
      mock.onAny('/err').reply(500);
    });

    afterEach(() => {
      mock.restore();
    });

    it('waits for requests to finish', done => {
      const handler = jest.fn();
      axios
        .get('/ok')
        .then(handler)
        .catch(handler);
      axios.get('/err').catch(handler);
      axios.waitForAll(() => {
        expect(handler).toHaveBeenCalledTimes(2);
        expect(handler.mock.calls[0][0].status).toBe(200);
        expect(handler.mock.calls[1][0].response.status).toBe(500);
        done();
      });
    });

    it('runs the callback immediately if there are no requests', done => {
      axios.waitForAll(done);
    });

    it('waits for requests on a specific URL', done => {
      const handler = jest.fn();
      axios
        .get('/ok')
        .then(handler)
        .catch(handler);
      axios.waitFor('/err', () => {
        done.fail();
      });
      axios.waitFor('/ok', () => {
        expect(handler).toHaveBeenCalledTimes(1);
        expect(handler.mock.calls[0][0].status).toBe(200);
        axios.waitForAll(done);
      });
    });
  });
});
