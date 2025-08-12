function toggleIframeAllowlist() {
  const checkbox = document.getElementById('application_setting_allow_iframes_in_markdown');
  const allowlistGroup = document.getElementById('iframe-allowlist-group');

  if (!checkbox || !allowlistGroup) return;

  function updateVisibility() {
    if (checkbox.checked) {
      allowlistGroup.style.display = '';
    } else {
      allowlistGroup.style.display = 'none';
    }
  }

  // Set initial state
  updateVisibility();

  // Listen for changes
  checkbox.addEventListener('change', updateVisibility);
}

export default function initIframeSettings() {
  toggleIframeAllowlist();
}
