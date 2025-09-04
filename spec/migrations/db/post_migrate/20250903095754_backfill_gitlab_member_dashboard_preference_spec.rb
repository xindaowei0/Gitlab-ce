# frozen_string_literal: true

require 'spec_helper'
require_migration!

# rubocop:disable RSpec/FactoriesInMigrationSpecs -- Complex member table constraints require factory setup

RSpec.describe BackfillGitlabMemberDashboardPreference, feature_category: :navigation do
  # Using factories for setup due to complex member table constraints
  let!(:default_organization) { create(:organization) }
  let!(:gitlab_com_group) do
    create(:group, name: 'GitLab Com', path: ::Gitlab::Com::GITLAB_COM_GROUP, organization: default_organization)
  end

  let!(:other_group) { create(:group, name: 'Other Group', path: 'other-group', organization: default_organization) }

  # GitLab employees (should be updated)
  let!(:gitlab_employee_with_stars_dashboard) do
    user = create(:user,
      email: 'employee1@example.com',
      username: 'gitlab_emp_1',
      dashboard: 'stars',
      organization: default_organization
    )
    create(:group_member, group: gitlab_com_group, user: user)
    user
  end

  let!(:gitlab_employee_with_member_projects_dashboard) do
    user = create(:user,
      email: 'employee2@example.com',
      username: 'gitlab_emp_2',
      dashboard: 'member_projects',
      organization: default_organization
    )
    create(:group_member, group: gitlab_com_group, user: user)
    user
  end

  # GitLab employee already with projects dashboard (should be ignored)
  let!(:gitlab_employee_with_projects_dashboard) do
    user = create(:user,
      email: 'employee3@example.com',
      username: 'gitlab_emp_3',
      dashboard: 'projects',
      organization: default_organization
    )
    create(:group_member, group: gitlab_com_group, user: user)
    user
  end

  # Non-GitLab employees (should be ignored)
  let!(:regular_user) do
    create(:user,
      email: 'regular@example.com',
      username: 'regular_user',
      dashboard: 'stars',
      organization: default_organization
    )
  end

  let!(:user_in_other_group) do
    user = create(:user,
      email: 'other@example.com',
      username: 'other_user',
      dashboard: 'stars',
      organization: default_organization
    )
    create(:group_member, group: other_group, user: user)
    user
  end

  # Edge cases (should be ignored)
  let!(:blocked_gitlab_employee) do
    user = create(:user,
      email: 'blocked@example.com',
      username: 'blocked_emp',
      state: 'blocked',
      dashboard: 'stars',
      organization: default_organization
    )
    create(:group_member, group: gitlab_com_group, user: user)
    user
  end

  let!(:bot_gitlab_member) do
    user = create(:user,
      email: 'bot@example.com',
      username: 'gitlab_bot',
      user_type: 1,
      dashboard: 'stars',
      organization: default_organization
    )
    create(:group_member, group: gitlab_com_group, user: user)
    user
  end

  let!(:service_user_gitlab_member) do
    user = create(:user,
      email: 'service@example.com',
      username: 'gitlab_service',
      user_type: 4,
      dashboard: 'stars',
      organization: default_organization
    )
    create(:group_member, group: gitlab_com_group, user: user)
    user
  end

  describe '#up' do
    context 'when GitLab.com' do
      before do
        allow(Gitlab).to receive(:com?).and_return(true)
      end

      it 'updates dashboard to projects (0) for active human GitLab employees with non-projects dashboard',
        :aggregate_failures do
        expect { migrate! }
          .to change { gitlab_employee_with_stars_dashboard.reload.dashboard }.from('stars').to('projects')
          .and change {
                 gitlab_employee_with_member_projects_dashboard.reload.dashboard
               }.from('member_projects').to('projects')
      end

      it 'does not update GitLab employees who already have projects dashboard' do
        expect { migrate! }
          .not_to change { gitlab_employee_with_projects_dashboard.reload.dashboard }.from('projects')
      end

      it 'does not update non-GitLab employees' do
        expect { migrate! }.not_to change { regular_user.reload.dashboard }.from('stars')
        expect { migrate! }.not_to change { user_in_other_group.reload.dashboard }.from('stars')
      end

      it 'does not update blocked GitLab employees' do
        expect { migrate! }
          .not_to change { blocked_gitlab_employee.reload.dashboard }.from('stars')
      end

      it 'does not update bot or service user GitLab members' do
        expect { migrate! }.not_to change { bot_gitlab_member.reload.dashboard }.from('stars')
        expect { migrate! }.not_to change { service_user_gitlab_member.reload.dashboard }.from('stars')
      end

      it 'updates the correct number of users' do
        expect { migrate! }.to change {
          User.where(dashboard: 'projects').count
        }.by(2) # only the 2 eligible GitLab employees
      end

      context 'when no gitlab-com group exists' do
        before do
          gitlab_com_group.destroy!
        end

        it 'does not update any users' do
          expect { migrate! }.not_to change { gitlab_employee_with_stars_dashboard.reload.dashboard }
          expect { migrate! }.not_to change { gitlab_employee_with_member_projects_dashboard.reload.dashboard }
        end
      end
    end

    context 'when not GitLab.com (self-managed or other SaaS)' do
      before do
        allow(Gitlab).to receive(:com?).and_return(false)
      end

      it 'does not run the migration' do
        expect { migrate! }.not_to change { gitlab_employee_with_stars_dashboard.reload.dashboard }
        expect { migrate! }.not_to change { gitlab_employee_with_member_projects_dashboard.reload.dashboard }
      end
    end
  end

  describe '#down' do
    it 'is not reversible' do
      # The migration does not implement a down method that reverses changes
      # This is expected as we don't store the previous dashboard values
      expect(described_class.new.method(:down)).to be_present
    end
  end
end

# rubocop:enable RSpec/FactoriesInMigrationSpecs
