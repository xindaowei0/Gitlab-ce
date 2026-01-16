import { __, sprintf } from '~/locale';
import { truncate } from '~/lib/utils/text_utility';

function addAriaLabels(checkboxes) {
  checkboxes.forEach((checkbox) => {
    // If we already get the ariaLabel from RTE/backend, return
    if (!checkbox || checkbox.hasAttribute('aria-label')) return;

    const parent = checkbox.closest('li, td, th').cloneNode(true);
    parent.querySelector('ul, ol')?.remove();
    const textContent = parent?.textContent?.trim();

    if (textContent?.length) {
      checkbox.setAttribute(
        'aria-label',
        sprintf(__('Check option: %{option}'), {
          option: truncate(textContent, 100),
        }),
      );
    }
  });
}

export { addAriaLabels };
