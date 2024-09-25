import { gql } from '@apollo/client/core';
import BaseProject from '~/graphql_shared/fragments/base_project.fragment.graphql';
import Project from 'ee_else_ce/graphql_shared/fragments/project.fragment.graphql';

const getFilterString = (filters) => {
  if (!filters || !Object.keys(filters).length) {
    return '';
  }

  const filterString = Object.entries(filters)
    .map(([key, value]) => `${key}: ${value}`)
    .join(', ');

  return filterString;
};

export const userProjectQuery = ({ projectTab } = {}) => {
  return gql`
    query {
      currentUser {
        id
        ${projectTab} {
          nodes {
            ...Project
          }
        }
      }
    }
    ${BaseProject}
    ${Project}
  `;
};

export const projectQuery = ({ filters } = {}) => {
  const filterString = getFilterString(filters);

  // eslint-disable-next-line @gitlab/require-i18n-strings
  return gql`
    query {
      projects(${filterString}) {
        nodes {
          ...Project
        }
      }
    }
    ${BaseProject}
    ${Project}
  `;
};
