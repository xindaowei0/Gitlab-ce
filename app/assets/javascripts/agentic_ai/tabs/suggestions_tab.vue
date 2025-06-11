<script>
import { GlAlert, GlIcon, GlEmptyState } from '@gitlab/ui';
import SuggestionCard from '../components/suggestion_card.vue';

export default {
  name: 'SuggestionsTab',
  components: {
    GlAlert,
    GlIcon,
    GlEmptyState,
    SuggestionCard,
  },
  props: {
    currentProject: {
      type: Object,
      required: false,
      default: null,
    },
    currentUser: {
      type: Object,
      required: false,
      default: null,
    },
    pageContext: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  data() {
    return {
      suggestions: [
        {
          id: 1,
          title: 'Troubleshoot Pipeline Failure',
          description: 'Analyze the failed pipeline #570 and identify the root cause',
          icon: 'search',
          type: 'issue',
          priority: 'High',
          estimatedTime: '2-3 min',
          confidence: 95,
          isUrgent: true,
          actions: [
            {
              id: 'investigate',
              label: 'Investigate',
              icon: 'search',
              primary: true,
              createTask: true,
            },
            {
              id: 'view-logs',
              label: 'View Logs',
              icon: 'document',
              primary: false,
              createTask: false,
            },
          ],
        },
        {
          id: 2,
          title: 'Auto-assign Reviewers',
          description: 'Based on code changes, suggest appropriate reviewers',
          icon: 'users',
          type: 'enhancement',
          priority: 'Medium',
          estimatedTime: '1 min',
          confidence: 87,
          actions: [
            {
              id: 'assign',
              label: 'Assign',
              icon: 'user-plus',
              primary: true,
              createTask: true,
            },
            {
              id: 'configure',
              label: 'Configure',
              icon: 'settings',
              primary: false,
              createTask: false,
            },
          ],
        },
        {
          id: 3,
          title: 'Security Scan',
          description: 'Run security analysis on recent changes',
          icon: 'shield',
          type: 'warning',
          priority: 'Medium',
          estimatedTime: '5 min',
          confidence: 92,
          actions: [
            {
              id: 'scan-now',
              label: 'Scan Now',
              icon: 'play',
              primary: true,
              createTask: true,
            },
          ],
        },
        {
          id: 4,
          title: 'Performance Check',
          description: 'Analyze potential performance impacts of this MR',
          icon: 'performance',
          type: 'optimization',
          priority: 'Low',
          estimatedTime: '3-4 min',
          confidence: 78,
          actions: [
            {
              id: 'analyze',
              label: 'Analyze',
              icon: 'chart',
              primary: true,
              createTask: true,
            },
          ],
        },
      ],
    };
  },
  computed: {
    contextualSuggestions() {
      return this.suggestions;
    },
    contextMessage() {
      const { controller, action } = this.pageContext;
      
      if (controller === 'projects/merge_requests' && action === 'show') {
        return 'Viewing: Merge Request #12345 with failed pipeline';
      } else if (controller === 'projects/pipelines' && action === 'show') {
        return 'Viewing pipeline with diagnostic suggestions';
      } else if (controller === 'projects' && action === 'show') {
        return 'Viewing project overview with optimization suggestions';
      }
      
      return 'Contextual DevOps suggestions for current page';
    },
  },
  methods: {
    dismissSuggestion(suggestionId) {
      this.suggestions = this.suggestions.filter(s => s.id !== suggestionId);
    },
  },
};
</script>

<template>
  <div class="suggestions-tab gl-p-4">

    <div class="suggestions-list gl-space-y-4">
      <suggestion-card
        v-for="suggestion in contextualSuggestions"
        :key="suggestion.id"
        :suggestion="suggestion"
        @apply="$emit('apply-suggestion', $event)"
        @dismiss="dismissSuggestion"
      />
    </div>

    <gl-empty-state
      v-if="contextualSuggestions.length === 0"
      title="No suggestions available"
      description="Navigate to a project page to see contextual DevOps suggestions."
      :svg-height="150"
    />
  </div>
</template>
