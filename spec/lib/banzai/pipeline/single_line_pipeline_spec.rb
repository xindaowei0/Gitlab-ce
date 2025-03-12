# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Banzai::Pipeline::SingleLinePipeline, feature_category: :markdown do
  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:issue) { create(:issue, project: project) }
  let_it_be(:merge_request) { create(:merge_request, source_project: project) }

  it_behaves_like 'sanitize pipeline'

  it 'does not process markdown' do
    text = '_italic_'

    expect(to_html(text)).to eq(text)
  end

  it 'escapes HTML' do
    text = '<p>Hello<br>World</p>'

    expect(to_html(text)).to eq('&lt;p&gt;Hello&lt;br&gt;World&lt;/p&gt;')
  end

  it 'handles emojis and autolinking' do
    text = ':smile: using http://example.com'
    result = to_html(text)

    expect(result).to include('gl-emoji')
    expect(result).to include('<a href="http://example.com"')
  end

  it 'recognizes references' do
    text = "Issue #{issue.to_reference}, MR #{merge_request.to_reference}"
    result = to_html(text)

    expect(result).to include('data-reference-type="issue"')
    expect(result).to include('data-reference-type="merge_request"')
  end

  it 'does not recognize user references' do
    text = "User #{user.to_reference}"

    expect(to_html(text)).to eq(text)
  end

  def to_html(text)
    described_class.to_html(text, project: project, pipeline: :single_line)
  end
end
