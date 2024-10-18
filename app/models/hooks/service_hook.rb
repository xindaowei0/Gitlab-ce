# frozen_string_literal: true

class ServiceHook < WebHook
  include Presentable

  extend ::Gitlab::Utils::Override

  self.allow_legacy_sti_class = true

  belongs_to :integration, optional: true
  belongs_to :instance_integration, optional: true

  validates :integration, presence: true, if: :integration
  validates :instance_integration, presence: true, if: :instance_integration

  def execute(data, hook_name = 'service_hook', idempotency_key: nil)
    super(data, hook_name, idempotency_key: idempotency_key)
  end

  override :parent
  delegate :parent, to: :integration
end
