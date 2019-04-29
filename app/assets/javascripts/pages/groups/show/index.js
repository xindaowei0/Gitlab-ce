import initGroupDetails from '../shared/group_details';
import leaveByUrl from '~/namespaces/leave_by_url';

document.addEventListener('DOMContentLoaded', () => {
  if (!document.querySelector('#js-group-security-dashboard')) initGroupDetails();
  leaveByUrl('group');
});
