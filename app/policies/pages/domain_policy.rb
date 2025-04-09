# frozen_string_literal: true

module Pages
  class DomainPolicy < BasePolicy
    delegate { @subject.project }

    rule { can?(:update_pages) }.policy do
      enable :read_pages_domains
      enable :update_pages_domains
    end
  end
end

Pages::DomainPolicy.prepend_mod_with('DomainPolicy')
