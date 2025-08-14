import Vue from 'vue';
import VueResizable from 'vue-resizable';

export function initDuoPanel() {
  const el = document.getElementById('duo-chat-panel');

  if (!el) {
    return false;
  }

  return new Vue({
    el,

    render(createElement) {
      return createElement(
        VueResizable,
        {
          props: {
            minWidth: 100,
            resizable: { left: true },
            active: ['l'],
          },
          class: 'gl-border-l gl-pt-10 !gl-left-auto !gl-h-[100vh]',
        },
        [
          createElement(
            'div',
            {
              class: 'gl-p-5',
            },
            // eslint-disable-next-line @gitlab/require-i18n-strings
            ["Hi! Let's pretend I'm Duo Chat"],
          ),
        ],
      );
    },
  });
}
