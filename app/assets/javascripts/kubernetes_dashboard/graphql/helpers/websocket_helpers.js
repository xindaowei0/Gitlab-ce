import { s__, sprintf } from '~/locale';
import { K8sCacheWrapper } from './k8s_cache_wrapper';

const createSocketUrl = (configuration) => {
  const { basePath, headers } = configuration;
  const baseUrl = basePath.replace('https://', '');
  const agentId = headers['GitLab-Agent-Id'];
  const token = headers['X-CSRF-Token'];
  return `wss://${baseUrl}/watch?gitlab-csrf-token=${token}&gitlab-agent-id=${agentId}`;
};

class WebSocketManager {
  constructor() {
    this.websocket = null;
    this.connectionPromise = null;
    this.cacheWrappers = {};
  }

  receiveMessage(event) {
    const data = JSON.parse(event?.data);
    if (!data) return;

    const { watchEvent, watchId } = data;
    const { type: eventType, object: eventData } = watchEvent;

    const query = this.cacheWrappers[watchId];
    if (!query) return;

    switch (eventType) {
      case 'ADDED':
        query.addData(eventData);
        break;
      case 'MODIFIED':
        query.modifyData(eventData);
        break;
      case 'DELETED':
        query.deleteData(eventData);
        break;
      default: {
        const message = sprintf(s__('KubernetesDashboard|Unknown event type: %{eventType}'), {
          eventType,
        });
        throw new Error(message);
      }
    }
  }

  clearWebsocket() {
    this.websocket = null;
    this.connectionPromise = null;
    this.cacheWrappers = {};
  }

  connectToWebsocket(configuration) {
    if (this.connectionPromise) {
      return this.connectionPromise;
    }

    this.connectionPromise = new Promise((resolve, reject) => {
      const socketUrl = createSocketUrl(configuration);
      this.websocket = new WebSocket(socketUrl, 'gitlab-agent-watch-api');

      this.websocket.onclose = () => this.clearWebsocket();
      this.websocket.onmessage = (event) => this.receiveMessage(event);
      this.websocket.onopen = () => resolve(this.websocket);
      this.websocket.onerror = (event) => {
        this.clearWebsocket();
        reject(event);
      };
    });

    return this.connectionPromise;
  }

  initConnection({ message, configuration, cacheParams }) {
    if (!this.cacheWrappers[message.watchId]) {
      this.cacheWrappers[message.watchId] = new K8sCacheWrapper(cacheParams);
    }

    return this.connectToWebsocket(configuration)
      .then((socket) => {
        socket.send(JSON.stringify({ type: 'watch', ...message }));
      })
      .catch((error) => {
        throw new Error(error.message ?? s__('KubernetesDashboard|Failed to connect to websocket'));
      });
  }
}

export const webSocketManager = new WebSocketManager();
