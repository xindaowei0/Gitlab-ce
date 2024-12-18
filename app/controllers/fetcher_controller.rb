# frozen_string_literal: true

class FetcherController < ApplicationController
  feature_category :error_budgets

  def index
    started = ::Gitlab::Metrics::System.monotonic_time
    n = BlackBox.fetch
    elapsed = ::Gitlab::Metrics::System.monotonic_time - started
    labels = { feature_category: feature_category }
    ::Gitlab::Metrics::BlackboxSlis.record_apdex(labels, elapsed)

    render json: { latency: n }
  rescue BlackBox::Error => ex
    labels = { feature_category: feature_category }
    ::Gitlab::Metrics::BlackboxSlis.record_error(labels)
    render json: { error: ex.message }
  end
end
