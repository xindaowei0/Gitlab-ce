import Api from '~/api';

let channel;
if (window.BroadcastChannel) {
  channel = new BroadcastChannel('mr_count_channel');
}

export function UpdateUserMergeRequestsCount(newCount) {
  document.querySelector('.merge-requests-count').textContent = newCount;
}

export function RefreshUserMergeRequests() {
  return Api.userCounts().then(({ data }) => {
    UpdateUserMergeRequestsCount(data.merge_requests);
    if (channel) {
      channel.postMessage(data.merge_requests);
    }
  });
  // missing catch is intentional as this is a send + forget
}

// Not supported in all browsers, but not polyfilling
// to keep bundle size small and
// no special functionality lost except cross tab notifications
if (window.BroadcastChannel) {
  channel.onmessage = ev => {
    UpdateUserMergeRequestsCount(ev.data);
  };
}
