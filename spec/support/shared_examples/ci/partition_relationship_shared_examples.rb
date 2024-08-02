# frozen_string_literal: true

RSpec.shared_examples 'including partition key for relation' do |relation_name|
  it "includes partition_id in the query for record's relation #{relation_name}" do
    reflection = subject.class._reflections[relation_name.to_s]
    collection_or_self = reflection.collection? ? :to_a : :self

    recorder = ActiveRecord::QueryRecorder.new { subject.try(relation_name).try(collection_or_self) }

    foreign_key_value = subject.try(reflection.options[:foreign_key])
    partition_foreign_key_value = subject.try(reflection.options[:partition_foreign_key])
    table = reflection.klass.table_name
    foreign_key = reflection.options[:foreign_key]
    partition_foreign_key = reflection.options[:partition_foreign_key]

    expression_match_foreign_key = %{(?=.*"#{table}"."#{foreign_key}" = #{foreign_key_value})}
    expression_match_partition_foreign_key =
      %{(?=.*"#{table}"."#{partition_foreign_key}" = #{partition_foreign_key_value})}
    expect(recorder.log)
      .to include(/#{expression_match_foreign_key}#{expression_match_partition_foreign_key}.*/)
  end
end
