import waitForPromises from 'helpers/wait_for_promises';

export const createTestPiniaAction =
  (store) =>
  // eslint-disable-next-line max-params
  async (action, payload, state, expectedMutations = [], expectedActions = []) => {
    const actionCalls = [];
    store.$onAction((actionCall) => {
      actionCalls.push(actionCall);
    });
    store.$patch(state);

    const result = await store[action](payload);

    actionCalls.shift();

    await waitForPromises();

    const expected = [...expectedMutations, ...expectedActions];
    if (expected.length) {
      expected.forEach((expectedAction) => {
        if (expectedAction.payload) {
          // eslint-disable-next-line jest/no-standalone-expect
          expect(store[expectedAction.type]).toHaveBeenCalledWith(expectedAction.payload);
        } else {
          // eslint-disable-next-line jest/no-standalone-expect
          expect(store[expectedAction.type]).toHaveBeenCalled();
        }
      });
    } else {
      // eslint-disable-next-line jest/no-standalone-expect
      expect(actionCalls.length).toBe(0);
    }

    return result;
  };

export const createCustomGetters =
  (getters) =>
  ({ store, options }) => {
    if (!options.getters) return;
    Object.keys(options.getters).forEach((getter) => {
      Object.defineProperty(store, getter, {
        get: () => getters()[store.$id][getter] || options.getters[getter].call(store),
      });
    });
  };
