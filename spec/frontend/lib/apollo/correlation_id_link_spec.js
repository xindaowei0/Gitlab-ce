import { ApolloLink, execute, Observable } from '@apollo/client/core';
import { getCorrelationIdLink } from '~/lib/apollo/correlation_id';

describe('getCorrelationIdLink', () => {
  let subscription;
  const mockCorrelationId = 'abc123';
  const mockData = { foo: { id: 1 } };

  afterEach(() => subscription?.unsubscribe());

  const makeMockTerminatingLink = () =>
    new ApolloLink(() =>
      Observable.of({
        data: mockData,
      }),
    );

  const createSubscription = (link, observer) => {
    const mockOperation = {
      operationName: 'someMockOperation',
      context: {
        response: {
          headers: {
            get: (name) => (name === 'X-Request-Id' ? mockCorrelationId : null),
          },
        },
      },
    };
    subscription = execute(link, mockOperation).subscribe(observer);
  };

  it('returns an ApolloLink', () => {
    expect(getCorrelationIdLink()).toEqual(expect.any(ApolloLink));
  });

  it('returns a memoized ApolloLink', () => {
    const link1 = getCorrelationIdLink();
    const link2 = getCorrelationIdLink();
    expect(link1).toBe(link2);
  });

  it('adds the correlation ID to the response', () => {
    const link = getCorrelationIdLink().concat(makeMockTerminatingLink());

    return new Promise((resolve) => {
      createSubscription(link, ({ correlationId }) => {
        expect(correlationId).toBe(mockCorrelationId);
        resolve();
      });
    });
  });

  it('does not modify the original response', () => {
    const link = getCorrelationIdLink().concat(makeMockTerminatingLink());

    return new Promise((resolve) => {
      createSubscription(link, (response) => {
        expect(response.data).toEqual(mockData);
        resolve();
      });
    });
  });
});
