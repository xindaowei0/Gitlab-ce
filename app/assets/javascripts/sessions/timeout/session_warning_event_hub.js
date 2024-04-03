import createEventHub from '~/helpers/event_hub_factory';

export default createEventHub();

export const EVENT_OPEN_SESSION_WARNING_BANNER = Symbol('OPEN');
export const EVENT_OPEN_SESSION_LOGOUT_MODAL = Symbol('OPEN');
