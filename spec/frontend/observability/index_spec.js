describe('Observability Index', () => {
  let element;
  let mockCreateApp;
  let mockMount;
  let mockH;
  let consoleWarnSpy;

  beforeEach(() => {
    // Set up DOM element
    element = document.createElement('div');
    element.id = 'js-observability';
    element.dataset.signozUrl = 'https://signoz.example.com';
    element.dataset.path = 'traces-explorer';
    document.body.appendChild(element);

    // Silence Vue warnings
    consoleWarnSpy = jest.spyOn(console, 'warn').mockImplementation(() => {});

    // Set up mocks
    mockMount = jest.fn();
    mockH = jest.fn();
    mockCreateApp = jest.fn().mockReturnValue({
      mount: mockMount,
    });

    // Reset modules and set up mocks
    jest.resetModules();
    jest.doMock('vue', () => ({
      createApp: mockCreateApp,
      h: mockH,
    }));

    // Mock ObservabilityApp component
    jest.doMock('~/observability/components/app.vue', () => ({}), { virtual: true });
  });

  afterEach(() => {
    document.body.innerHTML = '';
    consoleWarnSpy.mockRestore();
    jest.clearAllMocks();
  });

  it('initializes Vue app when element exists', () => {
    // Use jest.isolateModules to import
    let initObservability;
    jest.isolateModules(() => {
      initObservability = jest.requireActual('~/observability').default;
    });

    initObservability();

    // Verify app was created and mounted
    expect(mockCreateApp).toHaveBeenCalledTimes(1);
    expect(mockMount).toHaveBeenCalledWith(element);

    // Get render function
    const appConfig = mockCreateApp.mock.calls[0][0];

    // Call render to check h was called with correct props
    appConfig.render();

    expect(mockH).toHaveBeenCalledWith(expect.anything(), {
      signozUrl: 'https://signoz.example.com',
      path: 'traces-explorer',
    });
  });

  it('does not initialize Vue app when element does not exist', () => {
    document.body.innerHTML = '';

    // Use jest.isolateModules
    let initObservability;
    jest.isolateModules(() => {
      initObservability = jest.requireActual('~/observability').default;
    });

    initObservability();

    // Should not call createApp when element doesn't exist
    expect(mockCreateApp).not.toHaveBeenCalled();
  });
});
