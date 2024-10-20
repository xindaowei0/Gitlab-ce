# frozen_string_literal: true

RSpec.shared_examples 'visible participants for issuable with read ability' do |model_class|
  let_it_be(:user1) { create(:user) }

  let(:model) { model_class.to_s.classify.constantize }

  before do
    allow(Ability).to receive(:allowed?).with(anything, :"read_#{model_class}", anything).and_return(true)
    allow(model).to receive(:participant_attrs).and_return([:bar])
  end

  shared_examples 'check for participables read ability' do |ability_name, ability_source: nil|
    it 'receives expected ability' do
      instance = model.new
      source = ability_source == :participable_source ? participable_source : instance

      allow(instance).to receive(:bar).and_return(participable_source)
      allow(Ability).to receive(:allowed?).with(anything, ability_name, source)

      expect(instance.visible_participants(user1)).to be_empty
    end
  end

  context 'when source is an award emoji' do
    let(:participable_source) { build(:award_emoji, :upvote) }

    it_behaves_like 'check for participables read ability', :read_issuable_participables
  end

  context 'when source is a note' do
    let(:participable_source) { build(:note) }

    it_behaves_like 'check for participables read ability', :read_note
  end

  context 'when source is an internal note' do
    let(:participable_source) { build(:note, :confidential) }

    it_behaves_like 'check for participables read ability', :read_internal_note
  end

  context 'when source is a system note' do
    let(:participable_source) { build(:system_note) }

    it_behaves_like 'check for participables read ability', :read_note, ability_source: :participable_source
  end
end

RSpec.shared_context 'for Participable with mentions' do
  let_it_be(:author) { create(:user, username: 'note_author') }
  let_it_be(:user1) { create(:user, username: 'user1') }
  let_it_be(:user2) { create(:user, username: 'user2') }
  let_it_be(:project) { create(:project, :public, :repository, developers: [author, user1, user2]) }
  let_it_be(:note_desc) { "Mentions #{user1.to_reference} and #{user2.to_reference}" }
end

RSpec.shared_examples 'includes users mentioned in notes' do
  context 'when participable contain notes with mentions' do
    it 'participants include user mentioned in notes' do
      expect(participable).to receive(:referenced_users).once
      expect(participable.participants).to match_array([author, user1, user2])
    end

    context 'when participants_with_stored_user_mentions FF is disabled' do
      before do
        stub_feature_flags(participants_with_stored_user_mentions: false)
      end

      it 'participants include user mentioned in notes' do
        expect(participable).not_to receive(:referenced_users)
        expect(participable.participants).to match_array([author, user1, user2])
      end
    end
  end
end
