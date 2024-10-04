# frozen_string_literal: true

module VsCode
  module Settings
    COLLECTION_ID = "a33d77c2-6363-4fc9-9724-28e882c8a5d9"
    DEFAULT_MACHINE = {
      id: 1,
      uuid: "3aa16b0f-652e-4850-8429-a00190dac6aa",
      version: 1,
      setting_type: "machines",
      machines: [
        {
          id: 1,
          name: "GitLab WebIDE",
          platform: "GitLab"
        }
      ]
    }.freeze
    PROFILE_CONTENT = [
      {
        id: "TEST_1",
        name: "TEST_1",
        collection: COLLECTION_ID,
        contextId: "1234",
        useDefaultFlags: {
          settings: true,
          keybindings: true,
          snippets: true,
          tasks: true,
          extensions: false
        }
      }
    ].freeze
    PROFILE_TEST = {
      content: PROFILE_CONTENT.to_json.to_s,
      machineId: "3aa16b0f-652e-4850-8429-a00190dac6aa",
      setting_type: "profiles",
      version: 2
    }.freeze
    SETTINGS_TYPES = %w[settings extensions globalState machines keybindings snippets tasks profiles].freeze
    DEFAULT_SESSION = "1"
    NO_CONTENT_ETAG = "0"
  end
end
