import { __ } from '~/locale';

/**
 * Changes the namespace label when the gitlab-managed checkbox is checked/unchecked.
 */
const initGkNamespace = () => {
  const glManagedCheckbox = document.querySelector('#add-user-cluster-pane #cluster_managed');

  glManagedCheckbox.addEventListener('change', () => {
    const namespaceLabel = document.querySelector('#add-user-cluster-pane .js-namespace-label');
    const labelText = glManagedCheckbox.checked
      ? __('Project namespace prefix (optional, unique)')
      : __('Project namespace (optional, unique)');

    namespaceLabel.innerText = labelText;
  });
};

export default initGkNamespace;
