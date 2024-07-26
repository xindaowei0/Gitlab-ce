import { nextTick } from 'vue';
import { InternalEvents } from '~/tracking';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import Widget from '~/vue_merge_request_widget/components/widget/widget.vue';

jest.mock('~/tracking');

describe('~/vue_merge_request_widget/components/widget/telemetry.js', () => {
  let component;

  const createComponent = async ({ propsData } = {}) => {
    component = mountExtended(Widget, {
      propsData: {
        widgetName: 'WidgetSecurityReportsCE',
        isCollapsible: true,
        telemetry: true,
        ...propsData,
      },
    });

    await nextTick();
  };

  const findToggleButton = () => component.findComponentByTestId('toggle-button');
  const findActionButton = (testId) => component.findComponentByTestId(testId);

  const expandContent = () => findToggleButton().vm.$emit('click');

  describe('component name tier suffixes', () => {
    it('reports events with a CE suffix', async () => {
      await createComponent({ propsData: { widgetName: 'WidgetSecurityReportsCE' } });

      expect(InternalEvents.trackEvent).toHaveBeenCalledTimes(1);
      expect(InternalEvents.trackEvent).toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports',
      });
      expect(InternalEvents.trackEvent).not.toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports_ce',
      });
    });

    it('reports events with a EE suffix', async () => {
      await createComponent({ propsData: { widgetName: 'WidgetSecurityReportsEE' } });

      expect(InternalEvents.trackEvent).toHaveBeenCalledTimes(1);
      expect(InternalEvents.trackEvent).toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports',
      });
      expect(InternalEvents.trackEvent).not.toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports_ee',
      });
    });

    it('leaves non-CE & non-EE all caps suffixes intact', async () => {
      await createComponent({ propsData: { widgetName: 'WidgetSecurityReportsHI' } });

      expect(InternalEvents.trackEvent).not.toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports',
      });
      expect(InternalEvents.trackEvent).toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports_h_i',
      });
    });

    it("doesn't remove CE or EE from the middle of a widget name", async () => {
      await createComponent({ propsData: { widgetName: 'WidgetSecurityReportsEETest' } });

      expect(InternalEvents.trackEvent).toHaveBeenCalledWith('view_merge_request_widget', {
        label: 'security_reports_e_e_test',
      });
    });
  });

  describe('expand button', () => {
    it('triggers expand events when clicked', async () => {
      await createComponent({ propsData: { widgetName: 'WidgetSecurityReportsEE' } });
      InternalEvents.trackEvent.mockClear();

      await expandContent();

      expect(InternalEvents.trackEvent).toHaveBeenCalledTimes(2);
      expect(InternalEvents.trackEvent).toHaveBeenCalledWith('expand_merge_request_widget', {
        label: 'security_reports',
      });

      expect(InternalEvents.trackEvent).toHaveBeenCalledWith('expand_merge_request_widget', {
        label: 'security_reports',
        property: 'neutral',
      });
    });
  });

  it('triggers the "full report clicked" events when the appropriate button is clicked', async () => {
    await createComponent({
      propsData: {
        widgetName: 'WidgetSecurityReportsEE',
        content: [{ text: 'Hello world' }],
        actionButtons: [
          { id: 'ab-1', testId: 'ab-1', href: '/', text: 'btn' },
          {
            id: 'ab-2',
            testId: 'ab-2',
            href: '/',
            text: 'btn',
            trackFullReportClicked: true,
          },
        ],
      },
    });

    expandContent();

    InternalEvents.trackEvent.mockClear();

    // Should not trigger trackEvent because `trackFullReportClicked` is not true
    findActionButton('ab-1').vm.$emit('click');

    expect(InternalEvents.trackEvent).not.toHaveBeenCalled();

    // Should trigger because 'trackFullReportClicked' is true
    findActionButton('ab-2').vm.$emit('click');

    expect(InternalEvents.trackEvent).toHaveBeenCalledWith(
      'click_full_report_on_merge_request_widget',
      { label: 'security_reports' },
    );
  });

  describe('when disabled', () => {
    it("doesn't emit any telemetry events", async () => {
      await createComponent({
        propsData: {
          widgetName: 'WidgetSecurityReportsEE',
          content: [{ text: 'Hello world' }],
          telemetry: false,
          actionButtons: [
            {
              id: 'ab-2',
              testId: 'ab-2',
              href: '/',
              text: 'btn',
              trackFullReportClicked: true,
            },
          ],
        },
      });

      // Expand content
      expandContent();

      // Click on action button
      findActionButton('ab-2').vm.$emit('click');

      expect(InternalEvents.trackEvent).not.toHaveBeenCalled();
    });
  });
});
