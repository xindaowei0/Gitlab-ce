# frozen_string_literal: true

class GlqlController < GraphqlController # rubocop:disable Gitlab/NamespacedClass -- Disabling for proof of concept draft MR
  include Gitlab::Utils::StrongMemoize

  before_action :check_circuit_breaker, only: [:execute]

  GlqlQueryLockedError = Class.new(StandardError)

  def execute
    super
  rescue ActiveRecord::QueryAborted
    handle_query_timeout
  end

  private

  def check_circuit_breaker
    return unless glql_circuit_breaker.locked?

    raise GlqlQueryLockedError, "Query execution is locked for 15 minutes."
  end

  def glql_circuit_breaker
    Gitlab::Glql::CircuitBreaker.new(permitted_params[:query])
  end
  strong_memoize_attr :glql_circuit_breaker

  def handle_query_timeout
    glql_circuit_breaker.increment_failure

    glql_circuit_breaker.lock_circuit if glql_circuit_breaker.half_open?

    raise GlqlQueryLockedError, "Query execution is locked for 15 minutes." if glql_circuit_breaker.locked?

    raise ActiveRecord::QueryAborted
  end
end
