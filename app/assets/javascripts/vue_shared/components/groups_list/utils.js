import toast from '~/vue_shared/plugins/global_toast';
import { sprintf, __ } from '~/locale';

export const renderDeleteSuccessToast = (group) => {
  toast(
    sprintf(__("Group '%{group_name}' is being deleted."), {
      group_name: group.fullName,
    }),
  );
};

export const renderLeaveSuccessToast = (group) => {
  toast(
    sprintf(__("Left the '%{group_name}' group successfully."), {
      group_name: group.fullName,
    }),
  );
};

export const renderRestoreSuccessToast = (group) => {
  toast(
    sprintf(__("Group '%{group_name}' has been successfully restored."), {
      group_name: group.fullName,
    }),
  );
};

export const deleteParams = () => {
  // Overridden in EE
  return {};
};
