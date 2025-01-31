# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe CreateTriggerToCopySystemHooksToWebHooks, feature_category: :webhooks do
  let(:web_hooks) { table(:web_hooks) }
  let(:system_hooks) { table(:system_hooks) }

  let(:system_hook_attributes) { { name: 'Name', description: 'Desc', encrypted_url: 'ABC123' } }

  context 'when creating system_hooks' do
    it 'creates web_hooks of type SystemHook with the same attributes' do
      disable_migrations_output do
        reversible_migration do |migration|
          migration.before -> {
            expect { system_hooks.create!(**system_hook_attributes) }.not_to change { web_hooks.count }
          }

          migration.after -> {
            expect { system_hooks.create!(**system_hook_attributes) }.to change { web_hooks.count }.by(1)

            system_hook = system_hooks.last
            web_hook = web_hooks.last

            expect(web_hook.name).to eq(system_hook.name)
            expect(web_hook.description).to eq(system_hook.description)
            expect(web_hook.type).to eq('SystemHook')
            # system_hooks data is base64 encoded strings, whilst web_hooks are bytea
            expect(Base64.decode64(web_hook.encrypted_url)).to eq(system_hook.encrypted_url)
          }
        end
      end
    end
  end

  context 'when updating system_hooks' do
    let!(:existing_web_hook) { web_hooks.create!(name: 'Existing') }

    it 'updates the matching web_hooks with the same attributes' do
      disable_migrations_output do
        reversible_migration do |migration|
          migration.after -> {
            system_hooks.create!(**system_hook_attributes)

            system_hook = system_hooks.last
            web_hook = web_hooks.last

            system_hook.update!(name: 'New Name', description: 'New Desc')

            web_hook.reload
            existing_web_hook.reload

            expect(web_hook.name).to eq('New Name')
            expect(web_hook.description).to eq('New Desc')

            expect(existing_web_hook.name).to eq('Existing')
          }
        end
      end
    end
  end

  context 'when deleting system_hooks' do
    let!(:existing_web_hook) { web_hooks.create!(name: 'Existing') }

    it 'deletes the matching web_hooks' do
      disable_migrations_output do
        reversible_migration do |migration|
          migration.after -> {
            system_hooks.create!(**system_hook_attributes)

            system_hook = system_hooks.last
            web_hook = web_hooks.last

            expect { system_hook.destroy! }.to change { web_hooks.count }.by(-1)

            expect(web_hooks.find_by(id: web_hook.id)).to be_nil

            expect(web_hooks.find_by(id: existing_web_hook.id)).not_to be_nil
          }
        end
      end
    end
  end
end
