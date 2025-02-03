<script>
import { GlAvatarLabeled, GlBadge, GlFormCheckbox } from '@gitlab/ui';
import { __ } from '~/locale';
import TimeAgoTooltip from '../time_ago_tooltip.vue';
import ImportHistoryTableHeader from './import_history_table_header.vue';
import ImportHistoryTableRow from './import_history_table_row.vue';
import ImportHistoryTableSource from './import_history_table_source.vue';
import ImportHistoryTableRowDestination from './import_history_table_row_destination.vue';
import ImportHistoryTableRowRelations from './import_history_table_row_relations.vue';
import ImportHistoryTableRowErrors from './import_history_table_row_errors.vue';

/**
 * A flexible arrangement of import items, used for import history and displaying projects when importing from 3rd parties.
 *
 * Note that semantically this is *not* a table, as there are nested elements and disclosures.
 */
export default {
  name: 'ImportHistoryTable',
  components: {
    GlAvatarLabeled,
    GlBadge,
    TimeAgoTooltip,
    GlFormCheckbox,
    ImportHistoryTableRowDestination,
    ImportHistoryTableHeader,
    ImportHistoryTableSource,
    ImportHistoryTableRow,
    ImportHistoryTableRowRelations,
    ImportHistoryTableRowErrors,
  },
  props: {
    /**
     * each item should have
     * - source: Object
     * - destination: Object
     * - status: IMPORT_HISTORY_TABLE_STATUS
     * - startDate?: Date
     * - action?: Object
     * - nestedRow?: typeof item
     * - error?: Object
     * - relations?: Array
     */
    items: {
      type: Array,
      default: () => [],
      required: true,
    },
    /**
     * Whether or not the table should have some selectable rows
     */
    selectable: {
      type: Boolean,
      required: true,
    },
    /**
     * The headers used for the table
     */
    fields: {
      type: Array,
      default: () => [],
      required: true,
    },
  },
  computed: {
    selectableFields() {
      return this.selectable ? [...this.fields.slice(0, 3), __('Actions')] : this.fields;
    },
  },
  methods: {
    hasRelations(item) {
      return item.relations?.length > 0;
    },
    hasErrors(item) {
      return item.errors?.length > 0;
    },
    showToggle(item) {
      return this.hasRelations(item) || this.hasErrors(item) || item.nestedRow;
    },
  },
};
</script>

<template>
  <div>
    <import-history-table-header>
      <template #column-1>
        <gl-form-checkbox v-if="selectable" class="gl-min-h-0" />
        {{ __('Source name') }}
      </template>
      <template #column-2>{{ __('Destination') }}</template>
      <template #column-3>{{ __('Start date') }}</template>
      <template #column-4>{{ __('Status') }}</template>
    </import-history-table-header>
    <import-history-table-row
      v-for="item in items"
      :key="item.source"
      :selectable="selectable"
      :show-toggle="showToggle(item)"
    >
      <template #column-1>
        <import-history-table-source :source="item.source" />
      </template>
      <template #column-2>
        <import-history-table-row-destination :destination="item.destination" />
      </template>
      <template #column-3>
        <gl-avatar-labeled v-if="item.userAvatarProps" v-bind="item.userAvatarProps" :size="16" />
        <time-ago-tooltip :time="item.startDate" />
      </template>
      <template #column-4>
        <gl-badge v-bind="item.status">{{ item.status.label }}</gl-badge>
      </template>
      <template v-if="item.nestedRow" #nested-row>
        <import-history-table-row
          data-testid="import-history-table-row-nested"
          :is-nested="true"
          :show-toggle="showToggle(item.nestedRow)"
        >
          <template #column-1>
            <import-history-table-source :source="item.nestedRow.source" />
          </template>
          <template #column-2>
            <import-history-table-row-destination :destination="item.nestedRow.destination" />
          </template>
          <template #column-3>
            <gl-avatar-labeled
              v-if="item.nestedRow.userAvatarProps"
              v-bind="item.nestedRow.userAvatarProps"
              :size="16"
            />
            <time-ago-tooltip :time="item.nestedRow.startDate" />
          </template>
          <template #column-4>
            <gl-badge v-bind="item.nestedRow.status">{{ item.nestedRow.status.label }}</gl-badge>
          </template>
          <template #expanded-content>
            <import-history-table-row-relations
              v-if="hasRelations(item.nestedRow)"
              :relations="item.nestedRow.relations"
            />
            <import-history-table-row-errors
              v-if="hasErrors(item.nestedRow)"
              :errors="item.nestedRow.errors"
            />
          </template>
        </import-history-table-row>
      </template>
      <template #expanded-content>
        <import-history-table-row-relations v-if="hasRelations(item)" :relations="item.relations" />
        <import-history-table-row-errors v-if="hasErrors(item)" :errors="item.errors" />
      </template>
    </import-history-table-row>
  </div>
</template>
