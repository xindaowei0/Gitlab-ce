<script>
import { GlAlert, GlButton, GlSkeletonLoader } from '@gitlab/ui';
import { setUrlParams } from '~/lib/utils/url_utility';
import { s__, sprintf } from '~/locale';
import { WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import DeleteModal from '~/packages_and_registries/package_registry/components/delete_modal.vue';
import getPackageErrorsCountQuery from '~/packages_and_registries/package_registry/graphql/queries/get_package_errors_count.query.graphql';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { InternalEvents } from '~/tracking';

export default {
  components: {
    DeleteModal,
    GlAlert,
    GlButton,
    GlSkeletonLoader,
  },
  mixins: [InternalEvents.mixin()],
  inject: ['isGroupPage', 'fullPath'],
  apollo: {
    errorPackages: {
      query: getPackageErrorsCountQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          isGroupPage: this.isGroupPage,
        };
      },
      update(data) {
        return data[this.graphqlResource]?.packages ?? {};
      },
      error(error) {
        Sentry.captureException(error);
      },
    },
  },
  data() {
    return {
      errorPackages: {},
      itemsToBeDeleted: [],
    };
  },
  computed: {
    errorMessageBodyAlert() {
      if (this.singleErrorPackage) {
        return (
          this.singleErrorPackage.statusMessage ||
          s__(
            'PackageRegistry|There was a timeout and the package was not published. Delete this package and try again.',
          )
        );
      }

      return sprintf(
        s__(
          'PackageRegistry|Failed to publish %{count} packages. Delete these packages and try again.',
        ),
        {
          count: this.errorPackagesCount,
        },
      );
    },
    errorPackagesCount() {
      return this.errorPackages.count;
    },
    errorTitleAlert() {
      if (this.singleErrorPackage) {
        return sprintf(s__('PackageRegistry|There was an error publishing %{packageName}'), {
          packageName: this.singleErrorPackage.name,
        });
      }
      return sprintf(s__('PackageRegistry|There were errors publishing %{count} packages'), {
        count: this.errorPackagesCount,
      });
    },
    errorPackagesHref() {
      if (this.singleErrorPackage) {
        return '';
      }

      return setUrlParams({ status: 'error' }, window.location.href, true);
    },
    graphqlResource() {
      return this.isGroupPage ? WORKSPACE_GROUP : WORKSPACE_PROJECT;
    },
    showErrorPackageAlert() {
      return this.errorPackagesCount > 0;
    },
    singleErrorPackage() {
      if (this.errorPackagesCount === 1) {
        const [errorPackage] = this.errorPackages.nodes;
        return errorPackage;
      }

      return null;
    },
  },
  methods: {
    deleteItemsConfirmation() {
      this.$emit('confirm-delete', this.itemsToBeDeleted);
    },
    showConfirmationModal() {
      this.itemsToBeDeleted = [this.singleErrorPackage];
      this.$refs.deletePackagesModal.show();
    },
  },
};
</script>

<template>
  <div>
    <gl-skeleton-loader v-if="$apollo.queries.errorPackages.loading" :lines="3" />
    <gl-alert
      v-if="showErrorPackageAlert"
      class="gl-mb-5 gl-mt-2"
      variant="danger"
      :title="errorTitleAlert"
    >
      {{ errorMessageBodyAlert }}
      <template #actions>
        <gl-button
          v-if="singleErrorPackage"
          variant="confirm"
          data-event-tracking="click_delete_package_button"
          data-event-label="package_errors_alert"
          @click="showConfirmationModal"
          >{{ s__('PackageRegistry|Delete this package') }}</gl-button
        >
        <gl-button
          v-else
          :href="errorPackagesHref"
          variant="confirm"
          data-event-tracking="click_show_packages_with_errors_link"
          data-event-label="package_errors_alert"
          >{{ s__('PackageRegistry|Show packages with errors') }}</gl-button
        >
      </template>
    </gl-alert>
    <delete-modal
      ref="deletePackagesModal"
      :items-to-be-deleted="itemsToBeDeleted"
      @confirm="deleteItemsConfirmation"
    />
  </div>
</template>
