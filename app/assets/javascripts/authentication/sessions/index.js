import Vue from 'vue';
import SessionExpireModal from './components/session_expire_modal.vue';

export const initExpireSessionModal = () => {
  const el = document.getElementById('js-session-expire-modal');

  if (!el) return null;

  const { sessionTimeout } = el.dataset;
  return new Vue({
    el,
    render: (createElement) =>
      createElement(SessionExpireModal, {
        props: {
          sessionTimeout: parseInt(sessionTimeout, 10),
        },
      }),
  });
};
