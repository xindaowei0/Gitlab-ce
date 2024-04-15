# frozen_string_literal: true

require 'spec_helper'

require_migration!

RSpec.describe MigrateApplicationSettingsHelpText, feature_category: :database do
  let(:settings) { table(:application_settings) }
  let(:appearances) { table(:appearances) }

  let!(:application_setting) { settings.create!(sign_in_text: 'and sign in', help_text: 'help text to append') }
  let!(:description_html) { '<p>some description</p>' }
  let!(:appearance) do
    appearances.create!(title: 'title', description: 'some description', description_html: description_html)
  end

  it 'appends the application_setting text correctly' do
    expect { migrate! }.to change { appearance.reload.description }.from('some description')
      .to("some description\n\nand sign in\n\nhelp text to append")

    expect(appearance.description_html).to be_nil
  end

  it 'appends the application_setting text correctly when description is empty' do
    appearances.update!(description: '')
    expect { migrate! }.to change { appearance.reload.description }.from('')
      .to("and sign in\n\nhelp text to append")

    expect(appearance.description_html).to be_nil
  end

  it 'appends the application_setting text correctly when description and help_text are empty' do
    appearances.update!(description: '')
    application_setting.update!(help_text: '')
    expect { migrate! }.to change { appearance.reload.description }.from('')
      .to("and sign in")

    expect(appearance.description_html).to be_nil
  end

  it 'does not appends anything if the fields are empty' do
    application_setting.update!(sign_in_text: nil, help_text: nil)

    expect { migrate! }.not_to change { appearance.reload.description }.from('some description')

    expect(appearance.description_html).to eq(description_html)
  end

  it 'logs error when there are more than 1 ApplicationSetting records' do
    settings.create!

    expect { migrate! }.not_to change { appearance.description }.from('some description')
  end
end
