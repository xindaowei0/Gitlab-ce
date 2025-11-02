import {
  GlTable,
  GlLoadingIcon,
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlButton,
} from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import TokensTable from '~/vue_shared/access_tokens/components/personal_access_tokens/tokens_table.vue';
import { stubComponent } from 'helpers/stub_component';
import DateWithTooltip from '~/vue_shared/access_tokens/components/personal_access_tokens/date_with_tooltip.vue';

describe('Personal access tokens table component', () => {
  let wrapper;
  const tokens = [
    {
      name: 'Token 1',
      description: 'Description 1',
      expiresAt: '2010-10-10T12:34:56',
      lastUsedAt: null,
    },
    {
      name: 'Token 2',
      description: 'Description 2',
      expiresAt: '2024-07-14T12:34:56',
      lastUsedAt: '2015-05-12T15:42:28',
    },
  ];

  const createWrapper = ({ loading = false, stubTable = false } = {}) => {
    wrapper = mountExtended(TokensTable, {
      propsData: { tokens, loading },
      stubs: {
        GlTable: stubTable
          ? stubComponent(GlTable, {
              props: ['items', 'busy', 'stacked', 'showEmpty', 'emptyText'],
            })
          : GlTable,
      },
    });
  };

  const findTable = () => wrapper.findComponent(GlTable);
  const findHeaderCells = () => wrapper.findAll('thead th');
  const findRows = () => wrapper.findAll('tbody tr');
  const findCell = ({ row, column }) => findRows().at(row).findAll('td').at(column);
  const findNameButton = (row) => findCell({ row, column: 0 }).findComponent(GlButton);
  const findExpiration = (row) =>
    findCell({ row, column: 2 }).findAllComponents(DateWithTooltip).at(0);
  const findLastUsed = (row) =>
    findCell({ row, column: 2 }).findAllComponents(DateWithTooltip).at(1);
  const findActionDropdown = (row) =>
    findCell({ row, column: 3 }).findComponent(GlDisclosureDropdown);
  const findActionDropdownItems = (row) =>
    findActionDropdown(row).findAllComponents(GlDisclosureDropdownItem);

  it('shows table', () => {
    createWrapper({ stubTable: true });

    expect(findTable().props()).toHaveProperty('showEmpty');
    expect(findTable().props()).toMatchObject({
      items: tokens,
      busy: false,
      stacked: 'sm',
      emptyText: 'No access tokens',
    });
  });

  describe('when data is loading', () => {
    it('shows table as busy', () => {
      createWrapper({ loading: true, stubTable: true });

      expect(findTable().props('busy')).toBe(true);
    });

    it('shows loading icon', () => {
      createWrapper({ loading: true });

      expect(findTable().findComponent(GlLoadingIcon).props('size')).toBe('md');
    });
  });

  describe('table structure', () => {
    const headers = ['Name', 'Description', 'Status', 'Actions'];

    beforeEach(() => createWrapper());

    it('shows 4 columns', () => {
      createWrapper();

      expect(findHeaderCells()).toHaveLength(4);
    });

    it('shows 2 rows', () => {
      createWrapper();

      expect(findRows()).toHaveLength(2);
    });

    it.each(headers)('shows %s header', (name) => {
      expect(findHeaderCells().at(headers.indexOf(name)).text()).toBe(name);
    });
  });

  describe.each`
    row  | name         | description        | expiresText                | expiration               | lastUsedText                 | lastUsedAt
    ${0} | ${'Token 1'} | ${'Description 1'} | ${'Expires: Oct 10, 2010'} | ${'2010-10-10T12:34:56'} | ${'Never'}                   | ${null}
    ${1} | ${'Token 2'} | ${'Description 2'} | ${'Expires: Jul 14, 2024'} | ${'2024-07-14T12:34:56'} | ${'Last used: May 12, 2015'} | ${'2015-05-12T15:42:28'}
  `(
    'for $name token',
    ({ row, name, description, expiresText, expiration, lastUsedText, lastUsedAt }) => {
      beforeEach(() => createWrapper());

      describe('token name', () => {
        it('shows button', () => {
          expect(findNameButton(row).props('variant')).toBe('link');
          expect(findNameButton(row).text()).toBe(name);
        });

        it('emits select event when clicked', () => {
          findNameButton(row).vm.$emit('click');

          expect(wrapper.emitted('select')).toHaveLength(1);
          expect(wrapper.emitted('select')[0][0]).toBe(tokens[row]);
        });
      });

      it('shows token description', () => {
        expect(findCell({ row, column: 1 }).text()).toBe(description);
      });

      describe('token expiration', () => {
        it('shows date with tooltip', () => {
          expect(findExpiration(row).props()).toEqual({
            timestamp: expiration,
            icon: 'expire',
            token: tokens[row],
          });
        });

        it('shows text', () => {
          expect(findExpiration(row).text()).toContain(expiresText);
        });
      });

      describe('token last used', () => {
        it('shows date with tooltip', () => {
          expect(findLastUsed(row).props()).toEqual({
            timestamp: lastUsedAt,
            icon: 'hourglass',
            token: null,
          });
        });

        it('shows text', () => {
          expect(findLastUsed(row).text()).toContain(lastUsedText);
        });
      });

      describe('actions dropdown', () => {
        it('shows dropdown', () => {
          expect(findActionDropdown(row).props()).toMatchObject({
            category: 'tertiary',
            icon: 'ellipsis_v',
            noCaret: true,
          });
        });

        it('shows 3 dropdown items', () => {
          expect(findActionDropdownItems(row)).toHaveLength(3);
        });

        describe.each`
          index | text              | variant      | eventName
          ${0}  | ${'View details'} | ${undefined} | ${'select'}
          ${1}  | ${'Rotate'}       | ${undefined} | ${'rotate'}
          ${2}  | ${'Revoke'}       | ${'danger'}  | ${'revoke'}
        `('for $text option', ({ index, text, variant, eventName }) => {
          const findOption = () => findActionDropdownItems(row).at(index);

          it('shows text', () => {
            expect(findOption().text()).toBe(text);
          });

          it('has expected variant', () => {
            expect(findOption().props('item').variant).toBe(variant);
          });

          it(`emits ${eventName} event when clicked`, () => {
            findOption().props('item').action();

            expect(wrapper.emitted(eventName)).toHaveLength(1);
            expect(wrapper.emitted(eventName)[0][0]).toBe(tokens[row]);
          });
        });
      });
    },
  );
});
