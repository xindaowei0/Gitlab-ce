import { K8sCacheWrapper } from '~/kubernetes_dashboard/graphql/helpers/k8s_cache_wrapper';

describe('K8sCacheWrapper', () => {
  let mockClient;
  let wrapper;

  const mockQuery = 'MOCK_QUERY';
  const mockQueryField = 'mockField';
  const mockVariables = { namespace: 'default' };
  const mockMapFn = (data) => ({ ...data, mapped: true });

  beforeEach(() => {
    mockClient = {
      readQuery: jest.fn(),
      writeQuery: jest.fn(),
    };
    wrapper = new K8sCacheWrapper({
      client: mockClient,
      variables: mockVariables,
      query: mockQuery,
      queryField: mockQueryField,
      mapFn: mockMapFn,
    });
  });

  describe('addData', () => {
    it('should add new data when it does not exist', () => {
      const mockData = { metadata: { name: 'newResource' } };
      mockClient.readQuery.mockReturnValue({ [mockQueryField]: [] });

      wrapper.addData(mockData);

      expect(mockClient.writeQuery).toHaveBeenCalledWith({
        query: mockQuery,
        data: { [mockQueryField]: [{ ...mockData, mapped: true }] },
        variables: mockVariables,
      });
    });

    it('should update existing data when it already exists', () => {
      const mockData = { metadata: { name: 'existingResource' } };
      mockClient.readQuery.mockReturnValue({
        [mockQueryField]: [{ metadata: { name: 'existingResource' }, oldData: true }],
      });

      wrapper.addData(mockData);

      expect(mockClient.writeQuery).toHaveBeenCalledWith({
        query: mockQuery,
        data: { [mockQueryField]: [{ ...mockData, mapped: true }] },
        variables: mockVariables,
      });
    });
  });

  describe('modifyData', () => {
    it('should modify existing data', () => {
      const mockData = { metadata: { name: 'existingResource' }, newData: true };
      mockClient.readQuery.mockReturnValue({
        [mockQueryField]: [{ metadata: { name: 'existingResource' }, oldData: true }],
      });

      wrapper.modifyData(mockData);

      expect(mockClient.writeQuery).toHaveBeenCalledWith({
        query: mockQuery,
        data: { [mockQueryField]: [{ ...mockData, mapped: true }] },
        variables: mockVariables,
      });
    });

    it('should not modify data if resource does not exist', () => {
      const nonExistentData = { metadata: { name: 'nonExistingResource' } };
      mockClient.readQuery.mockReturnValue({
        [mockQueryField]: [{ metadata: { name: 'existingResource' } }],
      });

      wrapper.modifyData(nonExistentData);

      expect(mockClient.writeQuery).not.toHaveBeenCalled();
    });
  });

  describe('deleteData', () => {
    it('should delete existing data', () => {
      const mockData = { metadata: { name: 'existingResource' } };
      mockClient.readQuery.mockReturnValue({
        [mockQueryField]: [
          { metadata: { name: 'existingResource' } },
          { metadata: { name: 'anotherResource' } },
        ],
      });

      wrapper.deleteData(mockData);

      expect(mockClient.writeQuery).toHaveBeenCalledWith({
        query: mockQuery,
        data: { [mockQueryField]: [{ metadata: { name: 'anotherResource' } }] },
        variables: mockVariables,
      });
    });

    it('should not delete data if resource does not exist', () => {
      const mockData = { metadata: { name: 'nonExistingResource' } };
      mockClient.readQuery.mockReturnValue({
        [mockQueryField]: [{ metadata: { name: 'existingResource' } }],
      });

      wrapper.deleteData(mockData);

      expect(mockClient.writeQuery).not.toHaveBeenCalled();
    });
  });

  describe('writeErrorData', () => {
    it('should write error data', () => {
      const mockError = new Error('Test error');

      wrapper.writeErrorData(mockError);

      expect(mockClient.writeQuery).toHaveBeenCalledWith({
        query: mockQuery,
        variables: mockVariables,
        data: {
          [mockQueryField]: {
            error: { message: 'Test error' },
          },
        },
      });
    });
  });

  describe('readData', () => {
    it('should return data from readQuery', () => {
      const mockReadData = [{ name: 'resource1' }, { name: 'resource2' }];
      mockClient.readQuery.mockReturnValue({ [mockQueryField]: mockReadData });

      const result = wrapper.readData();

      expect(result).toEqual(mockReadData);
    });

    it('should return empty array if no data is found', () => {
      mockClient.readQuery.mockReturnValue(null);

      const result = wrapper.readData();

      expect(result).toEqual([]);
    });
  });
});
