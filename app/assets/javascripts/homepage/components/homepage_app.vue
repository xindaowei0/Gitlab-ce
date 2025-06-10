<script>
import MergeRequestsWidget from './merge_requests_widget.vue';
import ActivityWidget from './activity_widget.vue';
import TodosWidget from './todos_widget.vue';

export default {
  components: { MergeRequestsWidget, ActivityWidget, TodosWidget },
  props: {
    reviewRequestedLink: {
      type: String,
      required: true,
    },
    assignedToYouLink: {
      type: String,
      required: true,
    },
  },
};
</script>

<template>
  <div>
    <h1>{{ __("Today's highlights") }}</h1>
    <merge-requests-widget
      :review-requested-link="reviewRequestedLink"
      :assigned-to-you-link="assignedToYouLink"
    />
    <todos-widget />
    <activity-widget />
  </div>
</template>
