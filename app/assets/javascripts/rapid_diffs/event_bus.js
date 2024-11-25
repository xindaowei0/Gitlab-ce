import eventHubFactory from '~/helpers/event_hub_factory';

// used only for communication between adapters and external interactions (go to file, expand all files, etc.)
export const eventBus = eventHubFactory();
