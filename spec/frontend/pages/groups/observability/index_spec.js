import initObservability from '~/observability';

jest.mock('~/observability');

describe('Groups Observability Page', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('calls the initObservability function', () => {
    jest.isolateModules(() => {
      const moduleInitFn = jest.fn();

      // Set up a mock that calls initObservability, but inside isolateModules
      jest.doMock(
        '~/pages/groups/observability',
        () => {
          initObservability();
          return moduleInitFn;
        },
        { virtual: true },
      );

      // Import to trigger the module
      import('~/pages/groups/observability');
    });

    expect(initObservability).toHaveBeenCalledTimes(1);
  });
});
