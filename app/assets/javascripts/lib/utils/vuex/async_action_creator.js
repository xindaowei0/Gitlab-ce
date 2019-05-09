/**
 * Implements Async Action Creator pattern from Redux for Vuex.
 *
 * @param requestMutation Vuex mutation to be committed before making the async request
 * @param asyncRequest callback function which accepts the same paramters as a Vuex action and returns a Promise
 * @param receiveMutation Vuex mutation to be committed after the async request succeeds
 * @param receiveErrorMutation Vuex mutation to be committed after the async request failed
 * @returns {function(*=, *=): *} created Vuex action
 *
 * @see https://redux.js.org/advanced/async-actions#async-action-creators
 */
const asyncActionCreator = ({
  requestMutation,
  asyncRequest,
  receiveMutation,
  receiveErrorMutation,
}) => (context, payload) => {
  const { commit } = context;

  commit(requestMutation, { payload });
  return asyncRequest(context, payload)
    .then(result => {
      commit(receiveMutation, { payload, result });
      return result;
    })
    .catch(error => {
      commit(receiveErrorMutation, { payload, error });
      throw error;
    });
};

export default asyncActionCreator;
