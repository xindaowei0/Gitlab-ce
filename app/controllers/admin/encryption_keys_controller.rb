# frozen_string_literal: true

module Admin
  class EncryptionKeysController < Admin::ApplicationController
    feature_category :system_access

    def index
      @encryption_keys = EncryptionKey.all

      respond_to do |format|
        format.html
        format.js { head :ok }
      end
    end
  end
end
