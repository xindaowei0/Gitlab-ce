import { gql } from '@apollo/client/core';
import createDefaultClient from '~/lib/graphql';
import TaskQueue from '../utils/task_queue';
import { extractGroupOrProject } from '../utils/common';
import { joinPaths } from '../../lib/utils/url_utility';

const CONCURRENCY_LIMIT = 1;

const resolve = (obj) => {
  const key0 = Object.keys(obj).filter((key) => key !== '__typename')[0];
  return typeof obj[key0] === 'object' ? resolve(obj[key0]) : obj[key0];
};

const transform = (data, type) => {
  // legacy epics expect the id to be the last part of the GID
  if (type === 'String') return data?.split('/').pop();
  return data;
};

export default class Executor {
  #client;
  static taskQueue;

  init(client) {
    Executor.taskQueue = Executor.taskQueue || new TaskQueue(CONCURRENCY_LIMIT);

    const glqlPath =
      joinPaths(gon.relative_url_root || '', '/api/glql?') +
      new URLSearchParams(extractGroupOrProject());

    this.#client = client || createDefaultClient({}, { path: glqlPath });

    return this;
  }

  async execute(query, variables) {
    const resolvedVariables = (
      await Promise.all(
        variables.map(async (variable) => {
          const subquery = await this.#client.query({
            query: gql`
              ${variable.data}
            `,
          });
          return {
            [variable.key]: transform(resolve(subquery.data), variable.data_type),
          };
        }),
      )
    ).reduce((a, b) => ({ ...a, ...b }), {});

    const { data } = await Executor.taskQueue.enqueue(() =>
      this.#client.query({
        query: gql`
          ${query}
        `,
        variables: resolvedVariables,
      }),
    );

    return data;
  }
}

export const execute = async (query, variables) => {
  return new Executor().init().execute(query, variables);
};
