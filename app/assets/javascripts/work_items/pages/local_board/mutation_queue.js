import { MutationJob } from './mutation_job';

export class MutationQueue {
  #queue = [];

  #intervalHandle = null;

  work() {
    this.#intervalHandle = setInterval(() => {
      this.handleJob();
    }, 1000);
  }

  stop() {
    clearInterval(this.#intervalHandle);
  }

  enqueue(job) {
    this.#queue.push(job);
  }

  next() {
    return this.#queue.shift();
  }

  async handleJob() {
    const job = this.next();
    if (!job) {
      return;
    }
    const result = await job.execute();
    if (result.status === 'error' && result.rollback) {
      this.enqueue(new MutationJob(result.rollback));
    }
  }
}
