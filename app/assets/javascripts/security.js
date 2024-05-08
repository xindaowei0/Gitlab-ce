/**
 * If GitLab is opened by another window, avoid the opener window to control
 * GitLab. Nullifying the window.opener prevents the opener window from
 * changing the location and other potentially harmful actions.
 */
if (gon.features?.nullifyWindowOpener) {
  window.opener = null;
}
