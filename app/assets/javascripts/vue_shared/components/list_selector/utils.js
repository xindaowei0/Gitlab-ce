import Api from '~/api';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';
import axios from '~/lib/utils/axios_utils';
import { ACCESS_LEVEL_REPORTER_INTEGER } from '~/access_level/constants';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import groupsAutocompleteQuery from '~/graphql_shared/queries/groups_autocomplete.query.graphql';

const buildUrl = (urlRoot, url) => {
  let newUrl;
  if (urlRoot != null) {
    newUrl = urlRoot.replace(/\/$/, '') + url;
  }
  return newUrl;
};

export const fetchProjectGroups = (projectPath, search) => {
  return Api.projectGroups(projectPath, {
    search,
    with_shared: true,
    shared_min_access_level: ACCESS_LEVEL_REPORTER_INTEGER,
  }).then((data) =>
    data?.map((group) => ({
      text: group.full_name,
      value: group.name,
      ...convertObjectPropsToCamelCase(group),
    })),
  );
};

export const fetchAllGroups = async (apollo, search) => {
  return apollo
    .query({
      query: groupsAutocompleteQuery,
      variables: { search },
    })
    .then(({ data }) =>
      data?.groups.nodes.map((group) => ({
        text: group.fullName,
        value: group.name,
        ...group,
        id: getIdFromGraphQLId(group.id),
        type: 'group',
      })),
    );
};

export const fetchGroupsWithProjectAccess = () => {
  return axios.get(buildUrl(gon.relative_url_root || '', '/-/autocomplete/project_groups.json'), {
    params: {
      project_id: gon.current_project_id,
      with_project_access: true,
    },
  });
};
