import MockAdapter from 'axios-mock-adapter';
import axios from '~/lib/utils/axios_utils';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import { getLines } from '~/rapid_diffs/expand_lines/get_lines';

describe('getLines', () => {
  const diffLinesPath = '/lines';
  const view = 'inline';

  it('sends correct params for up direction', async () => {
    const mock = new MockAdapter(axios);
    mock.onGet('/lines').reply((config) => {
      expect(config.params).toEqual({
        unfold: true,
        since: 160,
        to: 179,
        closest_line_number: 100,
        offset: 20,
        bottom: false,
        view: 'inline',
      });
      return [HTTP_STATUS_OK, []];
    });

    await getLines({
      expandDirection: 'up',
      surroundingLines: [
        { newLineNumber: 100, oldLineNumber: 80 },
        { newLineNumber: 180, oldLineNumber: 160 },
      ],
      diffLinesPath,
      view,
    });
  });

  it('sends correct params for leading up direction', async () => {
    const mock = new MockAdapter(axios);
    mock.onGet('/lines').reply((config) => {
      expect(config.params).toEqual({
        unfold: true,
        since: 160,
        to: 179,
        closest_line_number: 0,
        offset: 20,
        bottom: false,
        view: 'inline',
      });
      return [HTTP_STATUS_OK, []];
    });

    await getLines({
      expandDirection: 'up',
      surroundingLines: [null, { newLineNumber: 180, oldLineNumber: 160 }],
      diffLinesPath,
      view,
    });
  });

  it('sends correct params for down direction', async () => {
    const mock = new MockAdapter(axios);
    mock.onGet('/lines').reply((config) => {
      expect(config.params).toEqual({
        unfold: true,
        closest_line_number: 180,
        since: 101,
        to: 120,
        offset: 20,
        bottom: true,
        view: 'inline',
      });
      return [HTTP_STATUS_OK, []];
    });

    await getLines({
      expandDirection: 'down',
      surroundingLines: [
        { newLineNumber: 100, oldLineNumber: 80 },
        { newLineNumber: 180, oldLineNumber: 160 },
      ],
      diffLinesPath,
      view,
    });
  });

  it('sends correct params for trailing down direction', async () => {
    const mock = new MockAdapter(axios);
    mock.onGet('/lines').reply((config) => {
      expect(config.params).toEqual({
        unfold: true,
        since: 181,
        to: 200,
        closest_line_number: 0,
        offset: 20,
        bottom: true,
        view: 'inline',
      });
      return [HTTP_STATUS_OK, []];
    });

    await getLines({
      expandDirection: 'down',
      surroundingLines: [{ newLineNumber: 180, oldLineNumber: 160 }, null],
      diffLinesPath,
      view,
    });
  });

  it('sends correct params for both direction', async () => {
    const mock = new MockAdapter(axios);
    mock.onGet('/lines').reply((config) => {
      expect(config.params).toEqual({
        unfold: false,
        since: 181,
        to: 199,
        bottom: false,
        offset: 20,
        view: 'inline',
      });
      return [HTTP_STATUS_OK, []];
    });

    await getLines({
      expandDirection: 'both',
      surroundingLines: [
        { newLineNumber: 180, oldLineNumber: 160 },
        { newLineNumber: 200, oldLineNumber: 180 },
      ],
      diffLinesPath,
      view,
    });
  });
});
