import Tracking from '~/tracking';
import { addShortcutsExtension } from '~/behaviors/shortcuts';
import ShortcutsWiki from '~/behaviors/shortcuts/shortcuts_wiki';
import { PanelBreakpointInstance } from '~/panel_breakpoint_instance';
import { getSidebarEl, expandWikiSidebar, collapseWikiSidebar } from './utils/sidebar_toggle';

const TRACKING_EVENT_NAME = 'view_wiki_page';
const TRACKING_CONTEXT_SCHEMA = 'iglu:com.gitlab/wiki_page_context/jsonschema/1-0-1';

export function mountWiki() {
  let sidebarExpanded = false;

  function sidebarExpandedByDefault() {
    return PanelBreakpointInstance.getBreakpointSize() === 'xl';
  }

  function loadSidebarState() {
    try {
      sidebarExpanded =
        JSON.parse(localStorage.getItem('wiki-sidebar-open')) ?? sidebarExpandedByDefault();
    } catch {
      sidebarExpanded = sidebarExpandedByDefault();
    }
  }

  function renderSidebar() {
    const sidebarEl = getSidebarEl();
    if (!sidebarEl) return;
    const { classList } = sidebarEl;
    loadSidebarState();
    if (sidebarExpanded) {
      if (classList.contains('sidebar-collapsed')) {
        expandWikiSidebar(false);
      }
    } else if (!classList.contains('sidebar-collapsed')) {
      collapseWikiSidebar(false);
    }
    // Prevent transition animations from triggering right on page load
    setTimeout(() => {
      classList.add('transition-enabled');
    }, 100);
  }

  function trackPageView() {
    const wikiPageContent = document.querySelector('.js-wiki-page-content[data-tracking-context]');
    if (!wikiPageContent) return;

    Tracking.event(document.body.dataset.page, TRACKING_EVENT_NAME, {
      label: TRACKING_EVENT_NAME,
      context: {
        schema: TRACKING_CONTEXT_SCHEMA,
        data: JSON.parse(wikiPageContent.dataset.trackingContext),
      },
    });
  }

  function initShortcuts() {
    addShortcutsExtension(ShortcutsWiki);
  }

  // Store pages list visibility in localStorage
  // Note: Uses 'wiki-sidebar-expanded' key (separate from 'wiki-sidebar-open' which controls sidebar itself)
  const pagesToggle = document.querySelector('.js-wiki-expand-pages-list');
  if (pagesToggle) {
    if (localStorage.getItem('wiki-sidebar-expanded') === 'expanded') {
      pagesToggle.closest('.wiki-list').classList.remove('collapsed');
    }
    pagesToggle.addEventListener('click', (e) => {
      pagesToggle.closest('.wiki-list').classList.toggle('collapsed');

      if (!pagesToggle.classList.contains('collapsed')) {
        localStorage.setItem('wiki-sidebar-expanded', 'expanded');
      } else {
        localStorage.removeItem('wiki-sidebar-expanded');
      }

      e.stopImmediatePropagation();
    });
  }

  const listToggles = document.querySelectorAll('.js-wiki-list-toggle');
  listToggles.forEach((listToggle) => {
    listToggle.querySelectorAll('a').forEach((link) => {
      link.addEventListener('click', (e) => e.stopPropagation());
    });

    listToggle.addEventListener('click', (e) => {
      listToggle.classList.toggle('collapsed');

      e.stopImmediatePropagation();
    });
  });

  window.addEventListener('resize', () => renderSidebar());
  renderSidebar();

  trackPageView();
  initShortcuts();
}
