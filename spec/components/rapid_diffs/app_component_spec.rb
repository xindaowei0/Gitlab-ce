# frozen_string_literal: true

require "spec_helper"

RSpec.describe RapidDiffs::AppComponent, type: :component, feature_category: :code_review_workflow do
  let(:diffs_slice) { Array.new(5) { build(:diff_file) } }
  let(:stream_url) { '/stream' }
  let(:show_whitespace) { true }
  let(:diff_view) { 'inline' }
  let(:update_user_endpoint) { '/update_user' }

  it "renders diffs slice" do
    render_component
    expect(page.all('diff-file').size).to eq(5)
  end

  it "renders app settings" do
    render_component
    settings = page.find('[data-view-settings]')
    expect(settings).not_to be_nil
    expect(settings['data-show-whitespace']).to eq('true')
    expect(settings['data-diff-view-type']).to eq(diff_view)
    expect(settings['data-update-user-endpoint']).to eq(update_user_endpoint)
  end

  it "renders stream container" do
    render_component
    container = page.find("#js-stream-container")
    expect(container).not_to be_nil
    expect(container['data-diffs-stream-url']).to eq(stream_url)
  end

  def render_component(**args)
    render_inline(described_class.new(
      diffs_slice:,
      stream_url:,
      show_whitespace:,
      diff_view:,
      update_user_endpoint:,
      **args
    ))
  end
end
