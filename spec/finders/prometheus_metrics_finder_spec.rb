# frozen_string_literal: true

require 'spec_helper'

describe PrometheusMetricsFinder, '#execute' do
  set(:project) { create(:project) }
  set(:project_metric) { create(:prometheus_metric, project: project) }
  set(:alt_metric) { create(:prometheus_metric, group: :system, title: 'Alt Title', y_label: 'Alt Label') }

  let(:both_metrics) { [project_metric, alt_metric] }
  let(:params) { {} }

  subject { described_class.new(params).execute }

  it { is_expected.to match_array both_metrics }

  context 'when project is provided' do
    let(:params) { { project: project } }

    it { is_expected.to match_array [project_metric] }
  end

  context 'when project is nil' do
    let(:params) { { project: nil } }

    it { is_expected.to match_array both_metrics }
  end

  context 'when group is provided' do
    let(:params) { { group: project_metric.group } }

    it { is_expected.to match_array [project_metric] }
  end

  context 'when group is nil' do
    let(:params) { { group: nil } }

    it { is_expected.to match_array both_metrics }
  end

  context 'when title is provided' do
    let(:params) { { title: project_metric.title } }

    it { is_expected.to match_array [project_metric] }
  end

  context 'when title is nil' do
    let(:params) { { title: nil } }

    it { is_expected.to match_array both_metrics }
  end

  context 'when y_label is provided' do
    let(:params) { { y_label: project_metric.y_label } }

    it { is_expected.to match_array [project_metric] }
  end

  context 'when y_label is nil' do
    let(:params) { { y_label: nil } }

    it { is_expected.to match_array both_metrics }
  end

  context 'when no match is found' do
    let(:params) { { project: project, group: alt_metric.group } }

    it { is_expected.to be_empty }
  end
end
