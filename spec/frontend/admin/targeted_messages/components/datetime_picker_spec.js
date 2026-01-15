import { mount } from '@vue/test-utils';
import { GlDatepicker } from '@gitlab/ui';
import DatetimePicker from 'ee/admin/targeted_messages/components/datetime_picker.vue';

describe('DatetimePicker', () => {
  let wrapper;

  const toDate = (day, time) => new Date(`${day}T${time}:00.000Z`);
  const findDatepicker = () => wrapper.findComponent(GlDatepicker);
  const findTimepicker = () => wrapper.find('[data-testid="time-picker"]');

  const testDay = '2022-03-22';
  const testTime = '01:23';

  function createComponent(props = {}) {
    wrapper = mount(DatetimePicker, {
      propsData: {
        value: toDate(testDay, testTime),
        ...props,
      },
    });
  }

  beforeEach(() => {
    createComponent();
  });

  it('renders the Date in the datepicker and timepicker inputs', () => {
    expect(findDatepicker().props()).toMatchObject({
      value: toDate(testDay, testTime),
      container: 'body',
      target: null,
    });
    expect(findTimepicker().element.value).toEqual(testTime);
  });

  it('renders with null value', () => {
    createComponent({ value: null });
    expect(findDatepicker().props('value')).toBeNull();
    expect(findTimepicker().element.value).toEqual('');
  });

  it('emits Date with the new day/old time when the date picker changes', () => {
    const newDay = '1992-06-30';
    const newTime = '08:00';

    findDatepicker().vm.$emit('input', toDate(newDay, newTime));
    expect(wrapper.emitted().input).toEqual([[toDate(newDay, testTime)]]);
  });

  it('preserves time when changing date', () => {
    const newDay = '2025-12-25';

    findDatepicker().vm.$emit('input', toDate(newDay, '14:30'));
    const emittedDate = wrapper.emitted().input[0][0];
    expect(emittedDate.getHours()).toBe(1);
    expect(emittedDate.getMinutes()).toBe(23);
  });

  it('emits Date with the old day/new time when the time picker changes', async () => {
    const newTime = '08:00';

    await findTimepicker().setValue(newTime);
    expect(wrapper.emitted().input).toEqual([[toDate(testDay, newTime)]]);
  });

  it('preserves date when changing time', async () => {
    const newTime = '15:45';

    await findTimepicker().setValue(newTime);
    const emittedDate = wrapper.emitted().input[0][0];
    expect(emittedDate.getFullYear()).toBe(2022);
    expect(emittedDate.getMonth()).toBe(2);
    expect(emittedDate.getDate()).toBe(22);
  });

  it('creates a new date when time is changed with null value', async () => {
    createComponent({ value: null });

    await findTimepicker().setValue('10:30');
    const emittedDate = wrapper.emitted().input[0][0];
    expect(emittedDate).toBeInstanceOf(Date);
    expect(emittedDate.getHours()).toBe(10);
    expect(emittedDate.getMinutes()).toBe(30);
  });

  it('accepts Date value', () => {
    const date = new Date();
    createComponent({ value: date });
    expect(findDatepicker().props('value')).toEqual(date);
  });

  it('accepts null value', () => {
    createComponent({ value: null });
    expect(findDatepicker().props('value')).toBeNull();
  });
});
