<script>
import { GlAvatar, GlButton, GlFormInput, GlIcon } from '@gitlab/ui';

export default {
  name: 'ChatTab',
  components: {
    GlAvatar,
    GlButton,
    GlFormInput,
    GlIcon,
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
    pageContext: {
      type: Object,
      default: () => ({}),
    },
  },
  data() {
    return {
      newMessage: '',
      messages: [
        {
          id: 1,
          type: 'agent',
          content: 'I noticed pipeline #570 failed. Would you like me to analyze the failure?',
          timestamp: new Date(Date.now() - 5 * 60 * 1000),
          actions: [
            {
              id: 'analyze',
              label: 'Troubleshoot',
              primary: true,
            },
            {
              id: 'view-logs',
              label: 'View logs',
              primary: false,
            },
          ],
        },
      ],
    };
  },
  methods: {
    sendMessage() {
      if (!this.newMessage.trim()) return;

      this.messages.push({
        id: Date.now(),
        type: 'user',
        content: this.newMessage,
        timestamp: new Date(),
      });

      setTimeout(() => {
        this.messages.push({
          id: Date.now() + 1,
          type: 'agent',
          content: 'I understand you want to know about that. Let me help you with that.',
          timestamp: new Date(),
        });
      }, 1000);

      this.newMessage = '';
    },
    handleAction(action, message) {
      this.$emit('chat-action', { action, message });
      
      this.messages.push({
        id: Date.now(),
        type: 'agent',
        content: `I'll ${action.label.toLowerCase()} for you right away.`,
        timestamp: new Date(),
      });
    },
    formatTime(timestamp) {
      return new Intl.DateTimeFormat('en-US', {
        hour: '2-digit',
        minute: '2-digit',
      }).format(new Date(timestamp));
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-col gl-h-[calc(100vh-200px)]">
    <div class="gl-flex-1 gl-p-4">
      <div
        v-for="message in messages"
        :key="message.id"
        class="chat-message gl-mb-4"
        :class="{
          'chat-message--agent': message.type === 'agent',
          'chat-message--user': message.type === 'user'
        }"
      >
        <div class="gl-display-flex gl-align-items-start">
          <span class="gl-flex gl-justify-center gl-text-subtle gl-font-sm gl-align-middle">
           Today {{ formatTime(message.timestamp) }}
          </span>
          
          <div class="gl-flex-grow-1">
            <div class="gl-my-4">
              <div class="gl-flex gl-space-x-2 gl-font-semibold">
                <gl-avatar
                  v-if="message.type === 'user'"
                  :src="currentUser?.avatar_url"
                  :alt="currentUser?.name"
                  :size="32"
                />
                <div
                  v-else
                  class="agent-avatar gl-display-flex gl-align-items-center gl-justify-content-center"
                >
                  {{ "Duo" }}
                </div>
                <span class="chat-sender gl-font-weight-semibold gl-font-sm">
                  {{ message.type === 'agent' ? 'Agent' : currentUser?.name }}
                </span>
              </div>
            </div>
            
            <div class="gl-mb-4">
              {{ message.content }}
            </div>
            
            <div
              v-if="message.actions && message.actions.length"
              class="chat-actions gl-mt-3"
            >
              <gl-button
                v-for="action in message.actions"
                :key="action.id"
                :variant="action.primary ? 'confirm' : 'default'"
                size="small"
                class="gl-mr-2"
                @click="handleAction(action, message)"
              >
                {{ action.label }}
              </gl-button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div class="gl-p-4 gl-border-t">
      <div class="gl-flex gl-gap-2">
        <gl-form-input
          v-model="newMessage"
          placeholder="Ask me anything about your workflow..."
          class="gl-flex-grow-1"
          @keydown.enter="sendMessage"
        ></gl-form-input>
        <gl-button
          class="!gl-rounded-full"
          icon="paper-airplane"
          variant="confirm"
          :disabled="!newMessage.trim()"
          @click="sendMessage"
        />
      </div>
    </div>
  </div>
</template>
