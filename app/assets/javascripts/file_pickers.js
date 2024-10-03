import { VARIANT_DANGER, createAlert } from '~/alert';
import { avatarI18n } from '~/profile/edit/constants';

export default function initFilePickers() {
  const filePickers = document.querySelectorAll('.js-filepicker');

  filePickers.forEach((filePicker) => {
    const maxFileSize = filePicker.dataset.maxFileSize || null;
    const button = filePicker.querySelector('.js-filepicker-button');

    button.addEventListener('click', () => {
      const form = button.closest('form');
      form.querySelector('.js-filepicker-input').click();
    });

    const input = filePicker.querySelector('.js-filepicker-input');

    input.addEventListener('change', () => {
      const form = input.closest('form');
      let filename = input.value.replace(/^.*[\\\/]/, ''); // eslint-disable-line no-useless-escape

      // Validate file size
      if (maxFileSize && input.files[0].size / 1000 > maxFileSize) {
        createAlert({
          message: avatarI18n.maximumFileSize,
          variant: VARIANT_DANGER,
        });
        // Clear display filename
        filename = '';
        // Clear file input field
        form.querySelector('.js-filepicker-input').value = '';
      }

      form.querySelector('.js-filepicker-filename').textContent = filename;
    });
  });
}
