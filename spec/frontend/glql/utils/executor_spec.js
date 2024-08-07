import { print } from 'graphql/language/printer';
import { executeQuery } from '~/glql/utils/executor';
import createDefaultClient from '~/lib/graphql';
import { MOCK_ISSUES } from '../mock_data';

jest.mock('~/lib/graphql', () => jest.fn());

const MOCK_QUERY_RESPONSE = { project: { issues: MOCK_ISSUES } };

describe('executeQuery', () => {
  let queryFn;

  const mockQueryResponse = (response) => {
    queryFn = jest.fn().mockResolvedValue({ data: response });
    createDefaultClient.mockReturnValue({
      query: queryFn,
    });
  };

  beforeEach(() => {
    gon.current_username = 'foobar';

    mockQueryResponse(MOCK_QUERY_RESPONSE);
  });

  afterEach(() => {
    delete gon.current_username;
  });

  it('executes a query using GLQL compiler', async () => {
    const { data, config } = await executeQuery('assignee = currentUser()');

    expect(print(queryFn.mock.calls[0][0].query)).toMatchInlineSnapshot(`
"{
  issues(assigneeUsernames: "foobar", first: 100) {
    nodes {
      id
      iid
      title
      webUrl
      reference
    }
    pageInfo {
      endCursor
      hasNextPage
    }
  }
}
"
`);

    expect(data).toEqual(MOCK_QUERY_RESPONSE);

    // default config options
    expect(config).toEqual({ display: 'list', fields: ['title'] });
  });

  it('includes fields provided in config, each field included just once', async () => {
    const { data, config } = await executeQuery(`
---
fields: title, id, title, iid, author, title
---
assignee = currentUser()
`);

    expect(print(queryFn.mock.calls[0][0].query)).toMatchInlineSnapshot(`
"{
  issues(assigneeUsernames: "foobar", first: 100) {
    nodes {
      id
      iid
      title
      webUrl
      reference
      author {
        id
        avatarUrl
        username
        name
        webUrl
      }
    }
    pageInfo {
      endCursor
      hasNextPage
    }
  }
}
"
`);

    expect(data).toEqual(MOCK_QUERY_RESPONSE);
    expect(config).toEqual({ display: 'list', fields: ['title', 'id', 'iid', 'author'] });
  });

  it('correctly reads limit, caption and display options from config', async () => {
    const { data, config } = await executeQuery(`
---
limit: 5
display: unorderedList
caption: 'My Issues'
---
assignee = currentUser()
`);

    expect(print(queryFn.mock.calls[0][0].query)).toMatchInlineSnapshot(`
"{
  issues(assigneeUsernames: "foobar", first: 5) {
    nodes {
      id
      iid
      title
      webUrl
      reference
    }
    pageInfo {
      endCursor
      hasNextPage
    }
  }
}
"
`);

    expect(data).toEqual(MOCK_QUERY_RESPONSE);
    expect(config).toEqual({
      display: 'unorderedList',
      fields: ['title'],
      limit: 5,
      caption: 'My Issues',
    });
  });
});
