# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ViteHelper, feature_category: :tooling do
  describe '#vite_page_entrypoint_path' do
    let(:path) { 'some_path' }
    let(:action) { 'show' }

    before do
      allow(helper.controller).to receive(:controller_path).and_return(path)
      allow(helper.controller).to receive(:action_name).and_return(action)
    end

    context 'when is create action' do
      let(:action) { 'create' }

      it 'transforms to "new" path' do
        expect(helper.vite_page_entrypoint_path).to eq("pages.#{path}.new.js")
      end
    end

    context 'when is update action' do
      let(:action) { 'update' }

      it 'transforms to "edit" path' do
        expect(helper.vite_page_entrypoint_path).to eq("pages.#{path}.edit.js")
      end
    end

    context 'when is show action' do
      let(:action) { 'show' }

      it 'passes through' do
        expect(helper.vite_page_entrypoint_path).to eq("pages.#{path}.#{action}.js")
      end
    end
  end
end
