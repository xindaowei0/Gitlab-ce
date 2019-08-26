# frozen_string_literal: true

require 'active_support/inflector'

module InjectEnterpriseEditionModule
  def prepend_if_ee(constant)
    prepend(constant.constantize) if Gitlab.ee?
  end

  def extend_if_ee(constant)
    extend(constant.constantize) if Gitlab.ee?
  end

  def include_if_ee(constant)
    include(constant.constantize) if Gitlab.ee?
  end

  def prepend_entity_if_ee(constant)
    return unless Gitlab.ee?

    ee_module = constant.constantize
    descendants.each { |descendant| descendant.prepend(ee_module) }
    prepend(ee_module)
  end
end

Module.prepend(InjectEnterpriseEditionModule)
