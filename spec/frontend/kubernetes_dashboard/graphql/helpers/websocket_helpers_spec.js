import { webSocketManager } from '~/kubernetes_dashboard/graphql/helpers/websocket_helpers';
import { K8sCacheWrapper } from '~/kubernetes_dashboard/graphql/helpers/k8s_cache_wrapper';

jest.mock('~/kubernetes_dashboard/graphql/helpers/k8s_cache_wrapper');

describe('websocket_helpers', () => {
  let mockWebSocket;

  const configuration = {
    basePath: 'https://example.com',
    headers: {
      'GitLab-Agent-Id': 'agent123',
      'X-CSRF-Token': 'token456',
    },
  };
  const cacheParams = {
    client: {},
    variables: {},
    query: {},
    queryField: 'field',
    mapFn: jest.fn(),
  };

  beforeEach(() => {
    mockWebSocket = {
      send: jest.fn(),
    };
    global.WebSocket = jest.fn(() => mockWebSocket);
  });

  afterEach(() => {
    webSocketManager.clearWebsocket();
    jest.clearAllMocks();
  });

  describe('initConnection', () => {
    it('should create a WebSocket with the correct URL', () => {
      const token = configuration.headers['X-CSRF-Token'];
      const agentId = configuration.headers['GitLab-Agent-Id'];
      const expectedUrl = `wss://example.com/watch?gitlab-csrf-token=${token}&gitlab-agent-id=${agentId}`;

      webSocketManager.connectToWebsocket(configuration);

      expect(global.WebSocket).toHaveBeenCalledWith(expectedUrl, 'gitlab-agent-watch-api');
    });

    it('should initialize connection and send message', async () => {
      const message = { watchId: 'watchId123', data: 'test' };

      const initPromise = webSocketManager.initConnection({
        message,
        configuration,
        cacheParams,
      });
      mockWebSocket.onopen();
      await initPromise;

      expect(K8sCacheWrapper).toHaveBeenCalledWith(cacheParams);
      expect(mockWebSocket.send).toHaveBeenCalledWith(
        JSON.stringify({ type: 'watch', ...message }),
      );
    });

    it('should throw an error if connection fails', async () => {
      const message = { watchId: 'watchId123', data: 'test' };
      const errorMessage = 'Connection failed';

      const initPromise = webSocketManager.initConnection({
        message,
        configuration,
        cacheParams,
      });
      mockWebSocket.onerror(new Error(errorMessage));

      await expect(initPromise).rejects.toThrow(errorMessage);
    });
  });

  describe('receiveMessage', () => {
    let cacheWrapper;

    beforeEach(() => {
      webSocketManager.cacheWrappers = {
        watchId123: {
          addData: jest.fn(),
          modifyData: jest.fn(),
          deleteData: jest.fn(),
        },
      };
      cacheWrapper = webSocketManager.cacheWrappers.watchId123;
    });

    it('should handle ADDED event', () => {
      const event = {
        data: JSON.stringify({
          watchId: 'watchId123',
          watchEvent: { type: 'ADDED', object: { id: 1 } },
        }),
      };
      webSocketManager.receiveMessage(event);
      expect(cacheWrapper.addData).toHaveBeenCalledWith({ id: 1 });
    });

    it('should handle MODIFIED event', () => {
      const event = {
        data: JSON.stringify({
          watchId: 'watchId123',
          watchEvent: { type: 'MODIFIED', object: { id: 1 } },
        }),
      };
      webSocketManager.receiveMessage(event);
      expect(cacheWrapper.modifyData).toHaveBeenCalledWith({ id: 1 });
    });

    it('should handle DELETED event', () => {
      const event = {
        data: JSON.stringify({
          watchId: 'watchId123',
          watchEvent: { type: 'DELETED', object: { id: 1 } },
        }),
      };
      webSocketManager.receiveMessage(event);
      expect(cacheWrapper.deleteData).toHaveBeenCalledWith({ id: 1 });
    });

    it('should throw an error for unknown event type', () => {
      const event = {
        data: JSON.stringify({
          watchId: 'watchId123',
          watchEvent: { type: 'UNKNOWN', object: { id: 1 } },
        }),
      };
      expect(() => webSocketManager.receiveMessage(event)).toThrow('Unknown event type: UNKNOWN');
    });
  });
});
