import $ from 'jquery';
import initConfirmModal from '~/confirm_modal';
import AddSshKeyValidation from '~/profile/add_ssh_key_validation';
import { initExpiresAtField } from '~/access_tokens/index';

initConfirmModal();

function initSshKeyValidation() {
  const input = document.querySelector('.js-add-ssh-key-validation-input');
  if (!input) return;

  const supportedAlgorithms = JSON.parse(input.dataset.supportedAlgorithms);
  const warning = document.querySelector('.js-add-ssh-key-validation-warning');
  const originalSubmit = input.form.querySelector('.js-add-ssh-key-validation-original-submit');
  const confirmSubmit = warning.querySelector('.js-add-ssh-key-validation-confirm-submit');
  const cancelButton = input.form.querySelector('.js-add-ssh-key-validation-cancel');

  const addSshKeyValidation = new AddSshKeyValidation(
    supportedAlgorithms,
    input,
    warning,
    originalSubmit,
    confirmSubmit,
    cancelButton,
  );
  addSshKeyValidation.register();
}

initSshKeyValidation();

initExpiresAtField();

// eslint-disable-next-line func-names
$(document).on('input.ssh_key', '#key_key', function () {
  const $title = $('#key_title');
  const comment = $(this)
    .val()
    .match(/^\S+ \S+ (.+)\n?$/);

  // Extract the SSH Key title from its comment
  if (comment && comment.length > 1) {
    $title.val(comment[1]).change();
  }
});
