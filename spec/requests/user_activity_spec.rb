require 'spec_helper'

describe 'Update of user activity' do
  let!(:user) { create(:user) }
  let!(:user2) { create(:user) }
  let!(:project) { create(:project, :public) }

  before do
    project.add_maintainer(user)
  end

  describe 'for Projects' do
    context 'without an authenticated user' do
      it 'does not update the last activity date' do
        get "/#{project.full_path}"

        expect(response.cookies['user_last_activity_on']).to be_nil
      end
    end

    context 'with an authenticated user' do
      before do
        login_as(user)
      end

      context 'with a POST request' do
        it 'does not update the last activity date' do
          post "/#{project.full_path}/archive"

          expect(response.cookies['user_last_activity_on']).to be_nil
        end
      end

      context 'with a GET request' do
        it 'updates the last activity date' do
          expect(Users::ActivityService).to receive(:new).and_call_original

          get "/#{project.full_path}"

          expect(response.cookies['user_last_activity_on']).to be_present
          expect(user.reload.last_activity_on).to eq(Date.today)
        end
      end

      context 'when cookie is valid' do
        it 'does not update the last activity date' do
          get "/#{project.full_path}"

          Timecop.travel(6.hours.from_now) do
            expect(Users::ActivityService).not_to receive(:new)

            get "/#{project.full_path}"
          end
        end
      end

      context 'when cookie is expired' do
        it 'updates the last activity date' do
          today = Date.today
          allow_any_instance_of(Gitlab::ExclusiveLease).to receive(:try_obtain).and_return(true)

          get "/#{project.full_path}"

          Timecop.travel(2.days.from_now) do
            expect(Users::ActivityService).to receive(:new).and_call_original

            get "/#{project.full_path}"

            expect(user.reload.last_activity_on).not_to eq(today)
            expect(user.reload.last_activity_on).to eq(Date.today)
          end
        end
      end
    end
  end
end
