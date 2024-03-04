# frozen_string_literal: true

require 'gitlab/dangerfiles/spec_helper'
require 'fast_spec_helper'
require 'rspec-parameterized'

require_relative '../../../danger/plugins/ci_templates'

RSpec.describe Tooling::Danger::CiTemplates, feature_category: :tooling do
  include_context "with dangerfile"
  subject(:ci_templates) { fake_danger.new(helper: fake_helper) }

  let(:fake_danger) { DangerSpecHelper.fake_danger.include(described_class) }

  before do
    allow(fake_helper).to receive(:ci?).and_return(ci_env)
  end

  describe '#check!' do
    context 'when not in ci environment' do
      let(:ci_env) { false }

      it 'does not add the warning' do
        expect(ci_templates).not_to receive(:message)
        expect(ci_templates).not_to receive(:markdown)
        expect(ci_templates).not_to receive(:warn)

        ci_templates.check!
      end
    end

    context 'when in ci environment' do
      let(:ci_env) { true }

      context 'when there are updated ci templates' do
        where do
          {
            'with ci template changes' => {
              modified_files: %w[lib/gitlab/ci/templates/ci_template.rb],
              changed_lines: [
                '+scope :blah, ->() { where(hidden: false) }'
              ]
            }
          }
        end
        with_them do
          before do
            allow(fake_helper).to receive(:changes).and_return(modified_files)
            allow(ci_templates).to receive(:message)
            allow(ci_templates).to receive(:markdown)
            allow(fake_helper).to receive(:markdown_list)
          end

          it 'adds the danger message, markdown and warning' do
            expect(ci_templates).to receive(:message)
            expect(ci_templates).to receive(:markdown)
            expect(ci_templates).to receive(:warn)

            ci_templates.check!
          end
        end
      end

      context 'when there are no updated ci templates' do
        it 'does not add the danger message, markdown and warning' do
          expect(ci_templates).not_to receive(:message)
          expect(ci_templates).not_to receive(:markdown)
          expect(ci_templates).not_to receive(:warn)

          ci_templates.check!
        end
      end
    end
  end

  describe '#check_for_modified_ci_templates' do
    context 'when not in ci environment' do
      let(:ci_env) { false }

      it 'does not add the warning' do
        expect(ci_templates).not_to receive(:warn)

        ci_templates.check_for_modified_ci_templates
      end
    end

    context 'when in ci environment' do
      let(:ci_env) { true }

      context 'when there are updated ci templates' do
        where do
          {
            'with ci template changes' => {
              modified_files: %w[lib/gitlab/ci/templates/ci_template.rb],
              changed_lines: [
                '+scope :blah, ->() { where(hidden: false) }'
              ]
            }
          }
        end
        with_them do
          before do
            allow(fake_helper).to receive(:changes).and_return(modified_files)
          end

          it 'adds the warning' do
            expect(ci_templates).to receive(:warn)

            ci_templates.check_for_modified_ci_templates
          end
        end
      end

      context 'when there are no updated ci templates' do
        it 'does not add the warning' do
          expect(ci_templates).not_to receive(:warn)

          ci_templates.check_for_modified_ci_templates
        end
      end
    end
  end
end
