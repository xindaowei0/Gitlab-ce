export class MutationJob {
  #handler = null;
  #rollback = null;

  constructor(handler, rollback) {
    this.#handler = handler;
    this.#rollback = rollback;
  }

  async execute() {
    const done = await this.#handler();
    if (!done) {
      return {
        status: 'error',
        rollback: this.#rollback,
      };
    }
    return {
      status: 'complete',
    };
  }
}
