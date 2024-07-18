# frozen_string_literal: true

require "spec_helper"

RSpec.describe Gitlab::Import::PlaceholderReferenceAliasResolver, feature_category: :importers do
  describe "ALIASES" do
    it "points to real columns" do
      Gitlab::Import::PlaceholderReferenceAliasResolver::ALIASES.each_value do |model_alias|
        model = model_alias[:model]

        model_alias[:columns].each_value do |value|
          expect(model.columns.map(&:name)).to include(value)
        end
      end
    end
  end

  describe ".aliased_model" do
    subject(:aliased_model) { described_class.aliased_model(model, aliases: aliases) }

    let(:aliases) { described_class::ALIASES }

    context "when not overwriting the aliases" do
      subject(:aliased_model) { described_class.aliased_model(model) }

      context "when model exists" do
        let(:model) { "Note" }

        it "returns the model" do
          expect(aliased_model).to eq(Note)
        end
      end
    end

    context "when the model has changed" do
      let(:model) { "Description" }

      let(:aliases) do
        {
          "Description" => {
            model: Note,
            columns: {
              "author_id" => "author_id"
            }
          }
        }
      end

      it "returns the new model name" do
        expect(aliased_model).to eq(Note)
      end
    end

    context "when requesting an unknown model" do
      let(:model) { "Blob" }

      it "returns a constantized version of the passed string after reporting a missing alias" do
        expect(Gitlab::ErrorTracking).to receive(:track_and_raise_for_dev_exception)
          .with(Gitlab::Import::PlaceholderReferenceAliasResolver::MissingAlias)

        expect(aliased_model).to eq(Blob)
      end
    end
  end

  describe ".aliased_column" do
    subject(:aliased_column) { described_class.aliased_column(model, column, aliases: aliases) }

    let(:model) { "Note" }
    let(:column) { "author_id" }

    let(:aliases) { described_class::ALIASES }

    context "when not overwriting the aliases" do
      subject(:aliased_column) { described_class.aliased_column(model, column) }

      it "returns the column" do
        expect(aliased_column).to eq("author_id")
      end
    end

    context "when the column has changed" do
      let(:aliases) do
        {
          "Note" => {
            model: Note,
            columns: {
              "author_id" => "user_id"
            }
          }
        }
      end

      it "returns the new column name" do
        expect(aliased_column).to eq("user_id")
      end
    end

    context "when the column doesn't exist" do
      let(:column) { "test123_id" }

      it "returns the same column after reporting a missing alias" do
        expect(Gitlab::ErrorTracking).to receive(:track_and_raise_for_dev_exception)
          .with(Gitlab::Import::PlaceholderReferenceAliasResolver::MissingAlias)

        expect(aliased_column).to eq("test123_id")
      end
    end
  end
end
