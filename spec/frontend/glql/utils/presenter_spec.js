import { presenterFor, mountPresenter } from '~/glql/utils/presenter';
import LinkPresenter from '~/glql/components/presenters/link.vue';
import TextPresenter from '~/glql/components/presenters/text.vue';
import { MOCK_FIELDS, MOCK_ISSUES } from '../mock_data';

describe('presenterFor', () => {
  it.each`
    dataType    | data                                 | presenter        | presenterName
    ${'string'} | ${'text'}                            | ${TextPresenter} | ${'TextPresenter'}
    ${'number'} | ${100}                               | ${TextPresenter} | ${'TextPresenter'}
    ${'object'} | ${{ title: 'title', webUrl: 'url' }} | ${LinkPresenter} | ${'LinkPresenter'}
  `('returns $presenterName for data type: $dataType', ({ data, presenter }) => {
    expect(presenterFor(data)).toBe(presenter);
  });
});

describe('mountPresenter', () => {
  it.each`
    displayType        | additionalProps
    ${'list'}          | ${{ listType: 'ul' }}
    ${'bulletList'}    | ${{ listType: 'ul' }}
    ${'unorderedList'} | ${{ listType: 'ul' }}
    ${'orderedList'}   | ${{ listType: 'ol' }}
    ${'numericList'}   | ${{ listType: 'ol' }}
  `(
    'mounts a ListPresenter for displayType: $displayType with additionalProps: $additionalProps',
    async ({ displayType, additionalProps }) => {
      const element = document.createElement('div');
      element.innerHTML =
        '<pre><code data-canonical-lang="glql">assignee = currentUser()</code></pre>';
      const data = MOCK_ISSUES;
      const config = { display: displayType, fields: MOCK_FIELDS };

      const vueApp = await mountPresenter(element.querySelector('[data-canonical-lang="glql"]'), {
        data,
        config,
      });

      expect(vueApp.$children[0].$options.name).toBe('ListPresenter');
      expect(vueApp.$children[0].$props.data).toBe(data);
      expect(vueApp.$children[0].$props.config).toBe(config);
      expect(vueApp.$children[0].$props).toMatchObject(additionalProps);
    },
  );
});
