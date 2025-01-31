# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe CreateTriggerToCopyWebHooksToSystemHooks, feature_category: :webhooks do
  let(:system_hooks) { table(:system_hooks) }
  let(:web_hooks) { table(:web_hooks) }

  let(:web_hook_attributes) do
    { name: 'Name', description: 'Desc', encrypted_url: Base64.encode64('https://example.com'), type: 'SystemHook' }
  end

  context 'when type is SystemHook' do
    context 'when creating web_hooks' do
      it 'creates system_hooks with the same attributes' do
        disable_migrations_output do
          reversible_migration do |migration|
            migration.before -> {
              expect { web_hooks.create!(**web_hook_attributes) }.not_to change { system_hooks.count }
            }

            migration.after -> {
              expect { web_hooks.create!(**web_hook_attributes) }.to change { system_hooks.count }.by(1)

              web_hook = web_hooks.last
              system_hook = system_hooks.last

              expect(system_hook.name).to eq(web_hook.name)
              expect(system_hook.description).to eq(web_hook.description)
              # system_hooks data is base64 encoded strings, whilst web_hooks are bytea
              expect(system_hook.encrypted_url).to eq(Base64.decode64(web_hook.encrypted_url))
            }
          end
        end
      end
    end

    context 'when updating web_hooks' do
      let!(:existing_system_hook) { system_hooks.create!(name: 'Existing') }

      it 'updates the matching system_hooks with the same attributes' do
        disable_migrations_output do
          reversible_migration do |migration|
            migration.after -> {
              web_hooks.create!(**web_hook_attributes)

              web_hook = web_hooks.last
              system_hook = system_hooks.last

              web_hook.update!(name: 'New Name', description: 'New Desc')

              system_hook.reload
              existing_system_hook.reload

              expect(system_hook.name).to eq('New Name')
              expect(system_hook.description).to eq('New Desc')

              expect(existing_system_hook.name).to eq('Existing')
            }
          end
        end
      end
    end

    context 'when deleting web_hooks' do
      let!(:existing_system_hook) { system_hooks.create!(name: 'Existing') }

      it 'deletes the matching system_hooks' do
        disable_migrations_output do
          reversible_migration do |migration|
            migration.after -> {
              web_hooks.create!(**web_hook_attributes)

              web_hook = web_hooks.last
              system_hook = system_hooks.last

              expect { web_hook.destroy! }.to change { system_hooks.count }.by(-1)

              expect(system_hooks.find_by(id: system_hook.id)).to be_nil

              expect(system_hooks.find_by(id: existing_system_hook.id)).not_to be_nil
            }
          end
        end
      end
    end
  end

  context 'when type is not SystemHook' do
    let(:web_hook_attributes) do
      { name: 'Name', description: 'Desc', encrypted_url: Base64.encode64('https://example.com'), type: 'ProjectHook' }
    end

    context 'when creating a web_hook' do
      it 'does not create a system hook' do
        disable_migrations_output do
          reversible_migration do |migration|
            migration.after -> {
              expect { web_hooks.create!(**web_hook_attributes.merge(type: 'ProjectHook')) }
                .not_to change { system_hooks.count }
            }
          end
        end
      end
    end

    context 'when deleting web_hooks' do
      let!(:existing_system_hook) { system_hooks.create!(name: 'Existing') }

      it 'does not delete any web hooks' do
        disable_migrations_output do
          reversible_migration do |migration|
            migration.after -> {
              web_hooks.create!(**web_hook_attributes)

              web_hook = web_hooks.last

              expect { web_hook.destroy! }.not_to change { system_hooks.count }
            }
          end
        end
      end
    end
  end
end
