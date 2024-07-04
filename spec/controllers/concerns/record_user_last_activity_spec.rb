# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RecordUserLastActivity, feature_category: :seat_cost_management do
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, group: group) }
  let_it_be(:user) { create(:user) }

  let(:controller_class) do
    # rubocop:disable Rails/ApplicationController -- This is a test controller
    Class.new(ActionController::Base) do
      include RecordUserLastActivity

      def initialize(user, group, project)
        @current_user = user
        @group = group
        @project = project
      end

      def request
        @request ||= Struct.new(:get?).new(true)
      end
    end
    # rubocop:enable Rails/ApplicationController
  end

  subject(:controller) { controller_class.new(user, group, project) }

  shared_examples 'does not update the user activity timestamps' do
    it 'does not update the user last activity' do
      expect { controller.set_user_last_activity }.not_to change { user.reload.last_activity_on }
    end

    it 'does not publish an activity event' do
      expect { controller.set_user_last_activity }.not_to publish_event(Users::ActivityEvent)
    end
  end

  shared_examples 'publishes an activity event' do
    it 'publishes a Users::ActivityEvent' do
      expect { controller.set_user_last_activity }
        .to publish_event(Users::ActivityEvent)
        .with({
          user_id: user.id,
          namespace_id: group.id
        })
    end
  end

  context 'when the request is a GET request' do
    it 'updates the user last activity' do
      expect { controller.set_user_last_activity }.to change { user.reload.last_activity_on }
    end

    context 'when a group is available' do
      it_behaves_like 'publishes an activity event'
    end

    context 'when no group is available' do
      let(:group) { nil }

      context 'when a project is available' do
        it_behaves_like 'publishes an activity event'
      end
    end

    context 'when there is no group or project' do
      let(:group) { nil }
      let(:project) { nil }

      it_behaves_like 'does not update the user activity timestamps'
    end
  end

  context 'when the request is not a GET request' do
    before do
      allow(controller.request).to receive(:get?).and_return(false)
    end

    it_behaves_like 'does not update the user activity timestamps'
  end

  context 'when the database is read-only' do
    before do
      allow(Gitlab::Database).to receive(:read_only?).and_return(true)
    end

    it_behaves_like 'does not update the user activity timestamps'
  end

  context 'when there is no current user' do
    before do
      allow(controller).to receive(:current_user).and_return(nil)
    end

    it_behaves_like 'does not update the user activity timestamps'
  end
end
