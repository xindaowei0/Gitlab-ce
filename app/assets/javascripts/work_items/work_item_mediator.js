export default class WorkItemMediator {
  static instance;

  constructor() {
    if (WorkItemMediator.instance) {
      // eslint-disable-next-line no-constructor-return
      return WorkItemMediator.instance;
    }
    this.linkedItems = {};
    WorkItemMediator.instance = this;
  }

  setLinkedItems(reference, linkedItems = []) {
    this.linkedItems[reference] = linkedItems;
  }

  getLinkedItems(reference) {
    return this.linkedItems[reference] || [];
  }
}
