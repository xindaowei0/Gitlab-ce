import { resetHTMLFixture, setHTMLFixture } from 'helpers/fixtures';
import store from '~/mr_notes/stores';
import { initHiddenFilesWarning } from '~/rapid_diffs/app/init_hidden_files_warning';

describe('Init hidden files warning', () => {
  let dispatch;

  const getMountElement = () => document.querySelector('[data-hidden-files-warning]');

  beforeEach(() => {
    dispatch = jest.spyOn(store, 'dispatch').mockResolvedValue();
    setHTMLFixture('<div data-hidden-files-warning data-metadata-endpoint="/metadata"></div>');
  });

  afterEach(() => resetHTMLFixture());

  it('sets metadata endpoint', () => {
    initHiddenFilesWarning();
    expect(store.state.diffs.endpointMetadata).toBe(getMountElement().dataset.metadataEndpoint);
  });

  it('fetches metadata', () => {
    initHiddenFilesWarning();
    expect(dispatch).toHaveBeenCalledWith('diffs/fetchDiffFilesMeta');
  });
});
