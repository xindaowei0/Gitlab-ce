import Vue from 'vue';
import { mount } from '@vue/test-utils';
import ResizableChartContainer from '~/vue_shared/components/resizable_chart/resizable_chart_container.vue';
import $ from 'jquery';

jest.mock('~/lib/utils/common_utils', () => ({
  debounceByAnimationFrame(onResize) {
    return jest.spyOn({ onResize }, 'onResize');
  },
}));

describe('Resizable Chart Container', () => {
  let wrapper;

  beforeEach(() => {
    wrapper = mount(ResizableChartContainer, {
      attachToDocument: true,
      scopedSlots: {
        default: `
        <div class="slot" slot-scope="{ width, height }">
          <span class="width">{{width}}</span>
          <span class="height">{{height}}</span>
        </div>
        `,
      },
    });
  });

  afterEach(() => {
    wrapper.destroy();
  });

  it('renders the component', () => {
    expect(wrapper.element).toMatchSnapshot();
  });

  it('updates the slot width and height props', done => {
    const width = Math.floor(Math.random() * 1000);
    const height = Math.floor(Math.random() * 1000);

    wrapper.vm.$refs.chartWrapper = { clientWidth: width, clientHeight: height };

    $(document).trigger('content.resize');

    Vue.nextTick()
      .then(() => {
        const widthNode = wrapper.find('.slot > .width');
        const heightNode = wrapper.find('.slot > .height');

        expect(parseInt(widthNode.text(), 10)).toEqual(width);
        expect(parseInt(heightNode.text(), 10)).toEqual(height);
        done();
      })
      .catch(done.fail);
  });

  it('calls onResize on manual resize', () => {
    $(document).trigger('content.resize');
    expect(wrapper.vm.debouncedResize).toHaveBeenCalled();
  });

  it('calls onResize on page resize', () => {
    window.dispatchEvent(new Event('resize'));
    expect(wrapper.vm.debouncedResize).toHaveBeenCalled();
  });
});
