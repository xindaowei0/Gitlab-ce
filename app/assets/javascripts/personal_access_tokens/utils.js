import { localeDateFormat } from '~/lib/utils/datetime_utility';
import { __ } from '~/locale';

const emptyDateField = __('Never');

export const timeFormattedAsDate = (time) => {
  return time ? localeDateFormat.asDate.format(new Date(time)) : emptyDateField;
};

export const timeFormattedAsDateFull = (time) => {
  return time ? localeDateFormat.asDateTimeFull.format(new Date(time)) : emptyDateField;
};
