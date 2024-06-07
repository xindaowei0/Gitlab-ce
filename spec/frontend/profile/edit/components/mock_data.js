export const mockSettings = {
  name: 'test',
  id: 1,
  pronouns: 'test_pronouns',
  pronunciation: 'test_pronunciation',
  email: 'test@example.com',
};

export const settingsDefaultProvides = {
  emailReadonly: false,
  emailHelpText: 'email help text',
  usernameReadonly: false,
  usernameHelpText: 'username help text',
  passwordAutomaticallySet: false,
  mainSettings: mockSettings,
};

export const defaultMainSettings = {
  email: 'test@example.com',
  name: 'test-user',
};
