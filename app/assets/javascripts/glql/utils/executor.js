import jsYaml from 'js-yaml';
import { once, camelCase, uniq } from 'lodash';
import { GitLabQueryLanguage } from '@gitlab/query-language';
import { gql } from '@apollo/client/core';
import createDefaultClient from '~/lib/graphql';
import { extractGroupOrProject, parseQueryText } from './common';

const initGlql = once(async () => {
  const glql = GitLabQueryLanguage();
  const { group, project } = extractGroupOrProject();
  [glql.group, glql.project, glql.username] = [group, project, gon.current_username];

  await glql.initialize();
  return glql;
});

const queryFields = ['id', 'iid', 'title', 'webUrl', 'reference'];
const displayFields = ['title'];

export async function executeQuery(string) {
  const glql = await initGlql();
  const client = createDefaultClient();
  const { frontmatter, query } = parseQueryText(string);
  const config = jsYaml.safeLoad(frontmatter) || {};
  config.fields = uniq(config.fields?.split(',').map((f) => camelCase(f.trim())) || displayFields);
  config.display = camelCase(config.display || 'table');
  glql.fields = uniq([...queryFields, ...config.fields]);

  const limit = Math.min(100, parseInt(config.limit, 10) || 100);

  const queryString = glql.compile('graphql', query, limit).output;
  const gqlQuery = gql`
    ${queryString}
  `;
  const { data } = await client.query({ query: gqlQuery });

  return { data, config };
}
