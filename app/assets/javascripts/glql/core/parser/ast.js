export const Types = {
  FIELD_NAME: 'field_name',
  STRING: 'string',
  COLLECTION: 'collection',
  FUNCTION_CALL: 'function_call',
};

class AstNode {
  constructor(type, { ...data }) {
    this.type = type;
    Object.assign(this, data);
  }

  withAlias(alias) {
    this.alias = alias;
    return this;
  }
}

export const fieldName = (name) => new AstNode(Types.FIELD_NAME, { value: name });
export const string = (value) => new AstNode(Types.STRING, { value });
export const functionCall = (name, args) => new AstNode(Types.FUNCTION_CALL, { name, args });
export const collection = (...values) => new AstNode(Types.COLLECTION, { value: values });
