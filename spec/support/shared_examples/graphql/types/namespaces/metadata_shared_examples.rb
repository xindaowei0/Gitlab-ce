# frozen_string_literal: true

RSpec.shared_examples "expose all metadata info fields for the namespace" do
  include GraphqlHelpers

  let(:type_specific_fields) { [] }

  specify do
    expected_fields = %i[
      defaultBranch
      timeTrackingLimitToHours
      initialSort
      isSignedIn
      isIssueRepositioningDisabled
      showNewWorkItem
      maxAttachmentSize
      hasProjects
      namespaceId
    ]

    expected_fields.push(*type_specific_fields)

    expect(described_class).to have_graphql_fields(*expected_fields)
  end
end

RSpec.shared_examples "common namespace metadata info values" do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  before do
    allow(Gitlab::CurrentSettings).to receive(:max_attachment_size).and_return(10)
  end

  where(:field, :value) do
    :time_tracking_limit_to_hours | false
    :initial_sort | lazy { user.user_preference&.issues_sort }
    :is_signed_in | true
    :max_attachment_size | "10 MiB"
  end

  with_them do
    it { expect(resolve_field(field, namespace, current_user: user)).to eq(value) }
  end
end
