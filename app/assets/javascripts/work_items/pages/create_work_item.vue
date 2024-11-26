<script>
import { visitUrl, getParameterByName } from '~/lib/utils/url_utility';
import CreateWorkItem from '../components/create_work_item.vue';
import { ROUTES } from '../constants';
import workItemRelatedItemQuery from '../graphql/work_item_related_item.query.graphql';

export default {
  name: 'CreateWorkItemPage',
  components: {
    CreateWorkItem,
  },
  inject: ['isGroup'],
  props: {
    workItemTypeName: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      relatedItem: null,
    };
  },
  apollo: {
    relatedItem: {
      query: workItemRelatedItemQuery,
      variables() {
        return {
          id: this.relatedItemId,
        };
      },
      skip() {
        return this.relatedItemId === null;
      },
      update(data) {
        return {
          id: this.relatedItemId,
          reference: data.workItem.reference,
          type: data.workItem.workItemType.name,
        };
      },
    },
  },
  computed: {
    relatedItemId() {
      return getParameterByName('related_item_id');
    },
  },
  methods: {
    workItemCreated(workItem) {
      if (this.$router) {
        this.$router.push({ name: ROUTES.workItem, params: { iid: workItem.iid } });
      } else {
        visitUrl(workItem.webUrl);
      }
    },
    handleCancelClick() {
      this.$router.go(-1);
    },
  },
};
</script>

<template>
  <create-work-item
    :work-item-type-name="workItemTypeName"
    :is-group="isGroup"
    :related-item="relatedItem"
    @workItemCreated="workItemCreated"
  />
</template>
