<script>
import { GlTabs, GlTab, GlBadge, GlButton, GlTooltipDirective } from '@gitlab/ui';
import SuggestionsTab from './tabs/suggestions_tab.vue';
import ChatTab from './tabs/chat_tab.vue';
import TasksTab from './tabs/tasks_tab.vue';
import Remove_group_link_button from '../members/components/action_buttons/remove_group_link_button.vue';

export default {
  name: 'AgenticAiApp',
  components: {
    GlTabs,
    GlTab,
    GlBadge,
    GlButton,
    SuggestionsTab,
    ChatTab,
    TasksTab,
    Remove_group_link_button,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    currentProject: {
      type: Object,
      default: null,
    },
    currentUser: {
      type: Object,
      default: null,
    },
    currentPageContext: {
      type: Object,
      default: () => ({}),
    },
  },
  data() {
    return {
      activeTab: 'suggestions',
      activeTasks: [
        {
          id: 1,
          title: 'Pipeline Analysis',
          description: 'Investigating failure in root-main-patch-93675',
          status: 'Running',
          progress: 75,
          startTime: 'Started 2 min ago',
        },
        {
          id: 2,
          title: 'Security Scan',
          description: 'Scanning recent commits for vulnerabilities',
          status: 'Queued',
          progress: 30,
          startTime: 'Waiting for pipeline analysis',
        },
      ],
    };
  },
  computed: {
    contextMessage() {
      if (this.currentPageContext.controller === 'projects' && this.currentPageContext.merge_request) {
        return `Merge Request #${this.currentPageContext.merge_request.id} with failed pipeline`;
      }
      return 'Viewing project with contextual suggestions';
    },
  },
  methods: {
    handleSuggestion(suggestion) {
      if (suggestion.createTask) {
        this.activeTasks.push({
          id: Date.now(),
          title: suggestion.action.label || 'New Task',
          description: `Executing: ${suggestion.action.label}`,
          status: 'Running',
          progress: 0,
          startTime: 'Just started',
        });
        
        this.activeTab = 'tasks';
        this.simulateTaskProgress(this.activeTasks[this.activeTasks.length - 1]);
      }
    },
    
    handleChatAction(data) {
      // Handle chat actions
    },
    
    handleTaskAction(action) {
      if (action.action === 'cancel') {
        this.activeTasks = this.activeTasks.filter(task => task.id !== action.taskId);
      } else if (action.action === 'pause') {
        const task = this.activeTasks.find(t => t.id === action.taskId);
        if (task) {
          task.status = 'Paused';
        }
      }
    },
    
    simulateTaskProgress(task) {
      const interval = setInterval(() => {
        if (task.progress < 100) {
          task.progress += Math.floor(Math.random() * 15) + 5;
          if (task.progress >= 100) {
            task.progress = 100;
            task.status = 'Completed';
            clearInterval(interval);
          }
        }
      }, 1000);
    },
  },
};
</script>

<template>
  <div class="agentic-ai-container">
    <div class="gl-flex gl-p-4">
      <div class="gl-flex gl-items-center gl-justify-between gl-grow">
        <h3 class="gl-heading-5 gl-m-0 gl-text-default !gl-font-semibold">
          {{ __("Agentic GitLab Duo") }}
        </h3>
        <div class="gl-flex gl-justify-between gl-gap-2 gl-items-end">
          <gl-button
            category="tertiary"
            class="agent-icon"
            icon="status-active"
            size="small"
          > 
            {{ __("Active") }} 
          </gl-button>
          <gl-button 
            v-gl-tooltip.left
            :title="__('Fullscreen')" 
            category="tertiary" 
            size="small" 
            icon="maximize"
          />
        </div>
      </div>
    </div>

    <gl-tabs 
      justified
      v-model="activeTab"
      class="panel-tabs"
    >
      <gl-tab tab-id="suggestions">
        <template #title>
          <span>Suggestions</span>
        </template>
        <suggestions-tab 
          :current-project="currentProject"
          :current-user="currentUser" 
          :page-context="currentPageContext"
          @apply-suggestion="handleSuggestion"
        />
      </gl-tab>

      <gl-tab tab-id="chat">
        <template #title>
          <span>Chat</span>
        </template>
        <chat-tab 
          :current-project="currentProject"
          :current-user="currentUser"
          :page-context="currentPageContext"
          @chat-action="handleChatAction"
        />
      </gl-tab>

      <gl-tab tab-id="tasks">
        <template #title>
          <span>Tasks</span>
          <gl-badge class="gl-ml-2">
            {{ activeTasks.length }}
          </gl-badge>
        </template>
        <tasks-tab 
          :active-tasks="activeTasks"
          @task-action="handleTaskAction"
        />
      </gl-tab>
    </gl-tabs>
  </div>
</template>
