/* eslint-disable func-names */

import $ from 'jquery';
import { renderGFM } from '~/behaviors/markdown/render_gfm';
import { createAlert } from '~/alert';
import axios from '~/lib/utils/axios_utils';
import { __ } from '~/locale';
import createEventHub from '~/helpers/event_hub_factory';
import { asyncInstance } from '~/behaviors/shortcuts';
import { addStopCallback } from '~/lib/mousetrap';
import { keysFor, TOGGLE_MARKDOWN_PREVIEW } from '~/behaviors/shortcuts/keybindings';

export const eventBus = createEventHub();

// MarkdownPreview
//
// Handles toggling the "Write" and "Preview" tab clicks, rendering the preview
// (including the explanation of quick actions), and showing a warning when
// more than `x` users are referenced.
//

const previewButtonSelector = '.js-md-preview-button';

class MarkdownPreview {
  // Minimum number of users referenced before triggering a warning
  referenceThreshold = 10;
  emptyMessage = __('Nothing to preview.');
  ajaxCache = {};
  lastTextareaHeight;
  lastTextareaPreviewed = null;

  constructor() {
    this.registerPreviewButtonEvents();
    this.registerHotkeys();
  }

  registerPreviewButtonEvents() {
    $(document).on('click', previewButtonSelector, (e) => {
      e.preventDefault();
      const $form = $(this).closest('form');
      const shouldShow = e.currentTarget.getAttribute('value') === 'preview';
      if (shouldShow) {
        this.showMarkdownPreview($form);
      } else {
        this.hideMarkdownPreview($form);
      }
    });

    $(document).on('mousedown', previewButtonSelector, function (e) {
      e.preventDefault();
      const $form = $(this).closest('form');
      $form.find(previewButtonSelector).removeClass('!gl-shadow-none !gl-bg-transparent');
    });

    $(document).on('mouseenter', previewButtonSelector, function (e) {
      e.preventDefault();
      const $form = $(this).closest('form');
      $form.find(previewButtonSelector).removeClass('!gl-bg-transparent');
    });

    $(document).on('mouseleave', previewButtonSelector, function (e) {
      e.preventDefault();
      const $form = $(this).closest('form');
      $form.find(previewButtonSelector).addClass('!gl-bg-transparent');
    });
  }

  registerHotkeys() {
    // eslint-disable-next-line promise/catch-or-return
    asyncInstance.then((instance) =>
      instance.add([TOGGLE_MARKDOWN_PREVIEW, this.toggleMarkdownPreview.bind(this)]),
    );

    addStopCallback((e, element, combo) =>
      keysFor(TOGGLE_MARKDOWN_PREVIEW).includes(combo) ? false : undefined,
    );
  }

  toggleMarkdownPreview(keyboardEvent) {
    let $target;
    $target = $(keyboardEvent.target);
    if ($target.is('textarea.markdown-area')) {
      this.showMarkdownPreview($target.closest('form'));
      keyboardEvent.preventDefault();
    } else if (this.lastTextareaPreviewed) {
      $target = this.lastTextareaPreviewed;
      this.hideMarkdownPreview($target.closest('form'));
      keyboardEvent.preventDefault();
    }
  }

  showMarkdownPreview($form) {
    if (!$form) {
      return;
    }

    eventBus.$emit('show', $form);

    this.lastTextareaPreviewed = $form.find('textarea.markdown-area');
    this.lastTextareaHeight = this.lastTextareaPreviewed.height();

    const $previewButton = $form.find(previewButtonSelector);

    if (!$previewButton.parents('.js-vue-markdown-field').length) {
      $previewButton.val('edit');
      $previewButton.children('span.gl-button-text').text(__('Continue editing'));
      $previewButton.addClass('!gl-shadow-none !gl-bg-transparent');
    }

    // toggle content
    $form.find('.md-write-holder').hide();
    $form.find('.md-preview-holder').show();
    $form.find('.haml-markdown-button, .js-zen-enter').addClass('!gl-hidden');

    this.showPreview($form);
  }

  hideMarkdownPreview($form) {
    if (!$form) {
      return;
    }

    eventBus.$emit('hide', $form);

    this.lastTextareaPreviewed = null;

    if (this.lastTextareaHeight) {
      $form.find('textarea.markdown-area').height(this.lastTextareaHeight);
    }

    const $previewButton = $form.find(previewButtonSelector);

    if (!$previewButton.parents('.js-vue-markdown-field').length) {
      $previewButton.val('preview');
      $previewButton.children('span.gl-button-text').text(__('Preview'));
    }

    // toggle content
    $form.find('.md-write-holder').show();
    $form.find('textarea.markdown-area').focus();
    $form.find('.md-preview-holder').hide();
    $form.find('.haml-markdown-button, .js-zen-enter').removeClass('!gl-hidden');

    MarkdownPreview.hideReferencedCommands($form);
  }

  showPreview($form) {
    const preview = $form.find('.js-md-preview');
    const url = preview.data('url');
    if (preview.hasClass('md-preview-loading')) {
      return;
    }

    const mdText = $form.find('textarea.markdown-area').val();

    if (mdText === undefined) {
      return;
    }

    if (mdText.trim().length === 0) {
      preview.text(this.emptyMessage);
      MarkdownPreview.hideReferencedUsers($form);
    } else {
      preview.addClass('md-preview-loading').text(__('Loading...'));
      this.fetchMarkdownPreview(mdText, url, (response) => {
        let body;
        if (response.body.length > 0) {
          ({ body } = response);
        } else {
          body = this.emptyMessage;
        }

        preview.removeClass('md-preview-loading').html(body);
        renderGFM(preview.get(0));
        this.renderReferencedUsers(response.references.users, $form);

        if (response.references.commands) {
          MarkdownPreview.renderReferencedCommands(response.references.commands, $form);
        }
      });
    }
  }

  fetchMarkdownPreview(text, url, success) {
    if (!url) {
      return;
    }
    if (text === this.ajaxCache.text) {
      success(this.ajaxCache.response);
      return;
    }
    axios
      .post(url, {
        text,
      })
      .then(({ data }) => {
        this.ajaxCache = {
          text,
          response: data,
        };
        success(data);
      })
      .catch(() =>
        createAlert({
          message: __('An error occurred while fetching Markdown preview'),
        }),
      );
  }

  static hideReferencedUsers($form) {
    $form.find('.referenced-users').hide();
  }

  renderReferencedUsers(users, $form) {
    const referencedUsers = $form.find('.referenced-users');
    if (referencedUsers.length) {
      if (users.length >= this.referenceThreshold) {
        referencedUsers.show();
        referencedUsers.find('.js-referenced-users-count').text(users.length);
      } else {
        referencedUsers.hide();
      }
    }
  }

  static hideReferencedCommands($form) {
    $form.find('.referenced-commands').hide();
  }

  static renderReferencedCommands(commands, $form) {
    const referencedCommands = $form.find('.referenced-commands');
    if (commands.length > 0) {
      referencedCommands.html(commands);
      referencedCommands.show();
    } else {
      referencedCommands.html('');
      referencedCommands.hide();
    }
  }
}

export default new MarkdownPreview();
