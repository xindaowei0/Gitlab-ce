# frozen_string_literal: true

RSpec.shared_examples Integrations::Base::AmazonQ do
  subject(:integration) { described_class.new }

  describe 'Validations' do
    context 'when active' do
      before do
        subject.active = true
      end

      it { is_expected.to validate_presence_of(:role_arn) }
    end

    context 'when inactive' do
      it { is_expected.not_to validate_presence_of(:role_arn) }
    end
  end

  describe '#execute' do
    let_it_be(:user) { build(:user) }
    let_it_be(:project) { build(:project) }

    it 'returns nil' do
      expect(integration.execute({})).to be_nil
    end
  end

  describe '#sections' do
    it 'returns sections' do
      expect(integration.sections).to eq([{
        type: 'amazon_q',
        title: 'Configure GitLab Duo with Amazon Q',
        description: described_class.help,
        plan: 'ultimate'
      }])
    end
  end

  describe '#editable?' do
    it 'returns false' do
      expect(integration.editable?).to be false
    end
  end

  describe 'class methods' do
    it 'defines integration title and description' do
      expect(described_class.title).to eq('Amazon Q')
      expect(described_class.to_param).to eq('amazon_q')
      expect(described_class.supported_events).to eq([])
      expect(described_class.description).to eq(
        'Use GitLab Duo with Amazon Q to create and review merge requests and upgrade Java.'
      )
      expect(described_class.help).to match(/http.+duo.amazon.q.index/)
      expect(described_class.help).to include(described_class.description)
      expect(described_class.help).to include(
        'GitLab Duo with Amazon Q is separate from GitLab Duo Pro and Enterprise.'
      )
    end
  end
end
