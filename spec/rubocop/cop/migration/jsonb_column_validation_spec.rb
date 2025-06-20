# frozen_string_literal: true

require 'rubocop_spec_helper'
require_relative '../../../../rubocop/cop/migration/jsonb_column_validation'

RSpec.describe RuboCop::Cop::Migration::JsonbColumnValidation, feature_category: :database do
  let(:offense) { "JSONB columns require schema validation with a size limit in [...]" }

  context 'when adding JSONB column using add_column' do
    context 'when no corresponding schema file exists' do
      before do
        allow(File).to receive(:exist?).and_return(false)
      end

      it 'registers an offense' do
        expect_offense(<<~RUBY)
          add_column :users, :preferences, :jsonb, default: {}, null: false
          ^^^^^^^^^^ #{offense}
        RUBY
      end
    end

    context 'when corresponding schema file exists' do
      before do
        allow(File).to receive(:exist?)
          .with(File.join(Dir.pwd, 'app/validators/json_schemas/users_preferences.json'))
          .and_return(true)
      end

      it 'does not register an offense' do
        expect_no_offenses(<<~RUBY)
          add_column :users, :preferences, :jsonb, default: {}, null: false
        RUBY
      end
    end
  end

  context 'when adding JSONB column with t.jsonb' do
    context 'when corresponding schema file exists' do
      before do
        allow(File).to receive(:exist?)
          .with(File.join(Dir.pwd, 'app/validators/json_schemas/user_settings_config.json'))
          .and_return(true)
      end

      it 'does not register an offense' do
        expect_no_offenses(<<~RUBY)
          create_table :user_settings do |t|
            t.jsonb :config, default: {}
            t.timestamps
          end
        RUBY
      end
    end

    context 'when no corresponding schema file exists' do
      before do
        allow(File).to receive(:exist?).and_return(false)
      end

      it 'registers an offense' do
        expect_offense(<<~RUBY)
          create_table :user_settings do |t|
            t.jsonb :config, default: {}
              ^^^^^ #{offense}
            t.timestamps
          end
        RUBY
      end
    end
  end
end
