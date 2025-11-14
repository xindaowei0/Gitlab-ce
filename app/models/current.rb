# frozen_string_literal: true

# rubocop:disable Gitlab/NamespacedClass -- We want this to be top level due to scope of use and no namespace due to ease of calling
class Current < ActiveSupport::CurrentAttributes
  class OrganizationNotAssignedError < RuntimeError
    def message
      'Assign an organization to Current.organization before calling it.'
    end
  end

  class OrganizationAlreadyAssignedError < RuntimeError
    def message
      'Current.organization has already been set in the current thread and should not be set again.'
    end
  end

  # watch background jobs need to reset on each job if using
  attribute :organization, :organization_assigned
  attribute :token_info

  attribute :cells_claims_leases

  def cells_claims_leases_for?(model_name)
    return false unless cells_claims_leases

    cells_claims_leases.fetch(model_name) do
      cells_claims_leases[model_name] =
        determine_cells_claims_leases_for(model_name)
    end
  end

  def organization=(value)
    # We want to explicitly allow only one organization assignment per thread
    # This fits the request/response cycle, but of course for rake tasks/background jobs that use the same thread,
    # we will need to reset as the first step in execution with Current.reset..if used at those layers.
    if organization_assigned
      Gitlab::ErrorTracking.track_and_raise_for_dev_exception(OrganizationAlreadyAssignedError.new)

      return # when outside of dev/test
    end

    self.organization_assigned = true

    Gitlab::ApplicationContext.push(organization: value)

    super(value)
  end

  def organization
    unless organization_assigned
      Gitlab::ErrorTracking.track_and_raise_for_dev_exception(OrganizationNotAssignedError.new)
    end

    Gitlab::Organizations::FallbackOrganizationTracker.trigger

    super
  end

  private

  # Do not allow to reset this
  def organization_assigned=(value)
    organization_assigned || super(value)
  end

  # TODO: After updating to Rails 7.2, move this logic to the attribute default.
  def cells_claims_leases
    result = super

    if result.nil?
      self.cells_claims_leases = Gitlab.config.cell.enabled &&
        Feature.enabled?(:cells_unique_claims) && # rubocop:disable Gitlab/FeatureFlagWithoutActor -- We can't easily tie this to an actor
        {}
    else
      result
    end
  end

  # rubocop:disable Gitlab/FeatureFlagWithoutActor -- We can't easily tie this to an actor
  # We use a switch case because we want to always use a symbol literal
  # for the feature flag name, so that our static analysis tools can find
  # them easier. See RuboCop Gitlab/FeatureFlagKeyDynamic
  def determine_cells_claims_leases_for(model_name)
    case model_name
    when 'Organizations::Organization'
      Feature.enabled?(:cells_unique_claims_organization)
    else
      false
    end
  end
  # rubocop:enable Gitlab/FeatureFlagWithoutActor
end
# rubocop:enable Gitlab/NamespacedClass
