export const ToggleFileAdapter = {
  clicks: {
    toggleFile() {
      const fileBody = this.diffElement.querySelector('[data-file-body]');

      fileBody.hidden = !fileBody.hidden;
    },
  },
};
