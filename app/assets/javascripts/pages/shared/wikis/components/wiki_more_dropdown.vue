<script>
import {
  GlIcon,
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlTooltipDirective,
} from '@gitlab/ui';
import { s__, __ } from '~/locale';
import printMarkdownDom from '~/lib/print_markdown_dom';
import { isTemplate } from '../utils';

export default {
  components: {
    GlIcon,
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  inject: [
    'newUrl',
    'print',
    'history',
    'templatesUrl',
    'templatesLinkClass',
    'cloneUrl',
    'cloneLinkClass',
  ],
  i18n: {
    wikiActions: s__('Wiki|Wiki actions'),
  },
  data() {
    return {
      isDropdownVisible: false,
    };
  },
  computed: {
    isTemplate,
    newItem() {
      return {
        text: s__('Wiki|New page'),
        href: this.newUrl,
        extraAttrs: {
          'data-testid': 'page-new-button',
        },
      };
    },
    historyItem() {
      return {
        text: this.isTemplate ? s__('Wiki|Template history') : s__('Wiki|Page history'),
        href: this.history,
        extraAttrs: {
          'data-testid': 'page-history-button',
        },
      };
    },
    printItem() {
      return {
        text: __('Print as PDF'),
        action: this.printPage,
        extraAttrs: {
          'data-testid': 'page-print-button',
        },
      };
    },
    templateItem() {
      return {
        text: __('Templates'),
        href: this.templatesUrl,
        extraAttrs: {
          class: this.templateLinkClass,
          'data-testid': 'page-templates-button',
        },
      };
    },
    cloneRepositoryItem() {
      return {
        text: __('Clone repository'),
        href: this.cloneUrl,
        extraAttrs: {
          class: this.cloneLinkClass,
          'data-testid': 'page-clone-button',
        },
      };
    },
    showDropdownTooltip() {
      return !this.isDropdownVisible ? this.$options.i18n.wikiActions : '';
    },
  },
  methods: {
    printPage() {
      printMarkdownDom({
        target: document.querySelector(this.print.target),
        title: this.print.title,
        stylesheet: this.print.stylesheet,
      });
    },
    showDropdown() {
      this.isDropdownVisible = true;
    },
    hideDropdown() {
      this.isDropdownVisible = false;
    },
  },
};
</script>
<template>
  <gl-disclosure-dropdown
    v-gl-tooltip="showDropdownTooltip"
    icon="ellipsis_v"
    category="tertiary"
    placement="right"
    no-caret
    data-testid="wiki-more-dropdown"
    @shown="showDropdown"
    @hidden="hideDropdown"
  >
    <gl-disclosure-dropdown-item v-if="newUrl" :item="newItem">
      <template #list-item>
        <gl-icon name="plus" class="gl-text-secondary" />
        {{ newItem.text }}
      </template>
    </gl-disclosure-dropdown-item>
    <gl-disclosure-dropdown-item v-if="templatesUrl" :item="templateItem">
      <template #list-item>
        <gl-icon name="template" class="gl-text-secondary" />
        {{ templateItem.text }}
      </template>
    </gl-disclosure-dropdown-item>
    <gl-disclosure-dropdown-item v-if="cloneUrl" :item="cloneRepositoryItem">
      <template #list-item>
        <gl-icon name="branch" class="gl-text-secondary" />
        {{ cloneRepositoryItem.text }}
      </template>
    </gl-disclosure-dropdown-item>
    <gl-disclosure-dropdown-item v-if="history" :item="historyItem">
      <template #list-item>
        <gl-icon name="history" class="gl-text-secondary" />
        {{ historyItem.text }}
      </template>
    </gl-disclosure-dropdown-item>
    <gl-disclosure-dropdown-item v-if="print && !isTemplate" :item="printItem">
      <template #list-item>
        <gl-icon name="document" class="gl-text-secondary" />
        {{ printItem.text }}
      </template>
    </gl-disclosure-dropdown-item>
  </gl-disclosure-dropdown>
</template>
