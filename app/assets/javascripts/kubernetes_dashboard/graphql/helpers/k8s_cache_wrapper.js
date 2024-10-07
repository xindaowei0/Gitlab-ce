import produce from 'immer';

const findResourceIndex = (sourceData, data) => {
  return sourceData.findIndex((resource) => resource?.metadata?.name === data?.metadata?.name);
};

export class K8sCacheWrapper {
  constructor({ client, variables, query, queryField, mapFn }) {
    Object.assign(this, { client, variables, query, queryField, mapFn });
  }

  addData(data) {
    this.updateData(data, (draftData) => {
      const index = findResourceIndex(draftData, data);
      if (index !== -1) {
        draftData[index] = this.mapFn(data);
      } else {
        draftData.push(this.mapFn(data));
      }
    });
  }

  modifyData(data) {
    this.updateData(data, (draftData) => {
      const index = findResourceIndex(draftData, data);
      if (index !== -1) {
        draftData[index] = this.mapFn(data);
      }
    });
  }

  deleteData(data) {
    this.updateData(data, (draftData) => {
      const index = findResourceIndex(draftData, data);
      if (index !== -1) {
        draftData.splice(index, 1);
      }
    });
  }

  updateData(data, updateFn) {
    const sourceData = this.readData();
    const updatedData = produce(sourceData, updateFn);
    if (sourceData !== updatedData) {
      this.writeData(updatedData);
    }
  }

  writeData(data) {
    this.client.writeQuery({
      query: this.query,
      data: { [this.queryField]: data },
      variables: this.variables,
    });
  }

  writeErrorData(error) {
    this.client.writeQuery({
      query: this.query,
      variables: this.variables,
      data: {
        [this.queryField]: {
          error: { message: error.message },
        },
      },
    });
  }

  readData() {
    return (
      this.client.readQuery({
        query: this.query,
        variables: this.variables,
      })?.[this.queryField] || []
    );
  }
}
