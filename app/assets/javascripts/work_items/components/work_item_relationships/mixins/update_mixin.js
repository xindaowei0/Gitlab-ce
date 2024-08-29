import { produce } from 'immer';

import { s__ } from '~/locale';

import { findLinkedItemsWidget } from '../../../utils';

import { LINKED_ITEM_TYPE_VALUE } from '../../../constants';

import workItemLinkedItemsQuery from '../../../graphql/work_item_linked_items.query.graphql';
import removeLinkedItemsMutation from '../../../graphql/remove_linked_items.mutation.graphql';
import addLinkedItemsMutation from '../../../graphql/add_linked_items.mutation.graphql';

const RELATIONSHIP_TYPE_ENUM = {
  relates_to: 'RELATED',
  blocks: 'BLOCKS',
  is_blocked_by: 'BLOCKED_BY',
};

export default {
  methods: {
    async removeLinkedItem({
      isRelationshipTypeChange = false,
      parentId,
      parentIid,
      workItemId,
      workItemFullPath,
    }) {
      try {
        const {
          data: {
            workItemRemoveLinkedItems: { errors },
          },
        } = await this.$apollo.mutate({
          mutation: removeLinkedItemsMutation,
          variables: {
            input: {
              id: parentId,
              workItemsIds: [workItemId],
            },
          },
          update: (cache, { data: { workItemRemoveLinkedItems } }) => {
            const errorMessages = workItemRemoveLinkedItems?.errors;
            if (errorMessages && errorMessages.length > 0) {
              [this.error] = errorMessages;
              return;
            }
            const queryArgs = {
              query: workItemLinkedItemsQuery,
              variables: { fullPath: workItemFullPath, iid: parentIid },
            };
            const sourceData = cache.readQuery(queryArgs);

            if (!sourceData) {
              return;
            }

            cache.writeQuery({
              ...queryArgs,
              data: produce(sourceData, (draftState) => {
                const linkedItems =
                  findLinkedItemsWidget(draftState.workspace.workItem).linkedItems?.nodes || [];
                const index = linkedItems.findIndex((item) => {
                  return item.workItem.id === workItemId;
                });
                linkedItems.splice(index, 1);
              }),
            });
          },
        });

        if (errors.length > 0) {
          [this.error] = errors;
          return;
        }

        if (!isRelationshipTypeChange) this.$toast.show(s__('WorkItem|Linked item removed'));
      } catch {
        this.error = this.$options.i18n?.removeLinkedItemErrorMessage;
      }
    },
    async addLinkedItem({
      isRelationshipTypeChange = false,
      relationshipType,
      workItemId,
      parentId,
      parentIid,
      workItemFullPath,
    }) {
      try {
        if (!isRelationshipTypeChange) {
          if (this.searchInProgress) {
            return;
          }
          this.isSubmitting = true;
        }

        const {
          data: {
            workItemAddLinkedItems: { errors },
          },
        } = await this.$apollo.mutate({
          mutation: addLinkedItemsMutation,
          variables: {
            input: {
              id: parentId,
              linkType: RELATIONSHIP_TYPE_ENUM[relationshipType],
              workItemsIds: [workItemId],
            },
          },
          update: (
            cache,
            {
              data: {
                workItemAddLinkedItems: { workItem },
              },
            },
          ) => {
            const queryArgs = {
              query: workItemLinkedItemsQuery,
              variables: { fullPath: workItemFullPath, iid: parentIid },
            };
            const sourceData = cache.readQuery(queryArgs);

            if (!sourceData) {
              return;
            }

            cache.writeQuery({
              ...queryArgs,
              data: produce(sourceData, (draftState) => {
                const linkedItemsWidget = findLinkedItemsWidget(draftState.workspace.workItem);

                linkedItemsWidget.linkedItems = findLinkedItemsWidget(workItem)?.linkedItems;
              }),
            });
          },
        });

        if (errors.length > 0) {
          [this.error] = errors;
          return;
        }

        if (!isRelationshipTypeChange) {
          this.workItemsToAdd = [];
          this.unsetError();
          this.showWorkItemsToAddInvalidMessage = false;
          this.linkedItemType = LINKED_ITEM_TYPE_VALUE.RELATED;
          this.$emit('submitted');
        }
      } catch (e) {
        this.error = this.$options.i18n?.addLinkedItemErrorMessage;
      } finally {
        if (isRelationshipTypeChange) this.isSubmitting = false;
      }
    },
    unsetError() {
      this.error = null;
    },
  },
};
