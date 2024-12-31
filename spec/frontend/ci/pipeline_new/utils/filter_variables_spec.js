import filterVariables from '~/ci/pipeline_new/utils/filter_variables';
import { mockVariables } from '../mock_data';

describe('Filter variables utility function', () => {
  it('filters variables that do not contain a key', () => {
    const expectedVaraibles = [
      {
        key: 'var_without_value',
        value: '',
      },
      {
        key: 'var_with_value',
        value: 'test_value',
      },
    ];

    expect(filterVariables(mockVariables)).toEqual(expectedVaraibles);
  });
});
