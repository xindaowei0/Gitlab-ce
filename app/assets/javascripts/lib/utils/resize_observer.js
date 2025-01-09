import ScrollParent from 'scrollparent';
import { contentTop } from './common_utils';

export function createResizeObserver() {
  return new ResizeObserver((entries) => {
    entries.forEach((entry) => {
      entry.target.dispatchEvent(new CustomEvent(`ResizeUpdate`, { detail: { entry } }));
    });
  });
}

/**
 * Watches for change in size of a container element (e.g. for lazy-loaded images)
 * and scrolls the target note to the top of the content area.
 * Stops watching after any user input. So if user opens sidebar or manually
 * scrolls the page we don't hijack their scroll position
 *
 * @param {Object} options
 * @param {string} options.targetId - id of element to scroll to
 * @param {string} options.container - Selector of element containing target
 * @param {Element} options.component - Element containing target
 *
 * @return {Object} - Contains ResizeObserver instance and cleanup function
 */
export function scrollToTargetOnResize({
  targetId = window.location.hash.slice(1),
  container = '#content-body',
} = {}) {
  if (!targetId) return null;

  const scrollContainer =
    ScrollParent(document.getElementById(targetId)) || document.documentElement;
  const scrollContainerIsDocument = scrollContainer === document.documentElement;

  const ro = createResizeObserver();
  const containerEl = scrollContainerIsDocument
    ? document.querySelector(container)
    : scrollContainer;

  let scrollListenerAdded = false;
  // let lastOffsetHeight = containerEl.offsetHeight;
  let lastScrollOffset = 0;
  let isAdjusting = false;
  let isScrolling = false;

  function handleScroll() {
    if (!isScrolling) {
      isScrolling = true;
      requestAnimationFrame(() => {
        isScrolling = false;
        // Put any visual updates here if needed
      });
    }

    // don't trigger scroll even from the scrollTo
    if (isAdjusting) return;

    const anchorEl = document.getElementById(targetId);
    if (!anchorEl) return;

    const currentScrollTop = scrollContainerIsDocument ? window.scrollY : scrollContainer.scrollTop;
    const anchorTop =
      anchorEl.getBoundingClientRect().top +
      (scrollContainerIsDocument ? window.scrollY : scrollContainer.scrollTop);

    // Update offset based on how far user has scrolled from the anchor
    lastScrollOffset = currentScrollTop - (anchorTop - contentTop());
  }

  function keepTargetAtTop() {
    const anchorEl = document.getElementById(targetId);
    if (!anchorEl) return;

    // lastOffsetHeight = e.detail.entry.target.offsetHeight;

    const anchorTop =
      anchorEl.getBoundingClientRect().top +
      (scrollContainerIsDocument ? window.scrollY : scrollContainer.scrollTop);

    // Add the accumulated scroll offset to maintain relative position
    const top = anchorTop - contentTop() + lastScrollOffset;

    // flag to disable scroll listener when triggering scroll programmatically
    isAdjusting = true;

    scrollContainer.scrollTo({
      top,
      behavior: 'instant',
    });

    // force repaint and wait a frame before we disable isAdjusting
    // eslint  -disable-next-line no-unused-expressions
    // anchorEl.offsetHeight;

    requestAnimationFrame(() => {
      isAdjusting = false;
    });

    if (!scrollListenerAdded) {
      scrollListenerAdded = true;
      // Add scroll listener to keep track of offset from anchor top
      if (scrollContainerIsDocument) {
        // For document scrolling, we need to listen to window
        window.addEventListener('scroll', handleScroll, { passive: true });
      } else {
        scrollContainer.addEventListener('scroll', handleScroll, { passive: true });
      }
    }
  }

  containerEl.addEventListener('ResizeUpdate', keepTargetAtTop);
  ro.observe(containerEl);

  // return cleanup function
  return function cleanup() {
    // add a slight delay to this to allow for a final scroll to the
    // element once notes have finished
    setTimeout(() => {
      ro.unobserve(containerEl);
      containerEl.removeEventListener('ResizeUpdate', keepTargetAtTop);
      if (scrollContainerIsDocument) {
        window.removeEventListener('scroll', handleScroll);
      } else {
        scrollContainer.removeEventListener('scroll', handleScroll);
      }
    }, 100);
  };
}
