# typed: false
# frozen_string_literal: true

RSpec.describe QueryPackwerk::Violations do
  include_context "pseudo packs"

  describe "#where" do
    it "can query violations" do
      violation_counts = described_class.where(privacy: true).map(&:type).tally

      expect(violation_counts).to eq({ "privacy" => 5 })
    end

    it "can use the `===` interface for things like regex matching a field" do
      violations = described_class.where(constant_name: /::Beekeeping/).map(&:class_name)

      expect(violations).to eq(["::Beekeeping::HoneyProduction::Nectars"])
    end

    it "finds a constant named without its leading ::" do
      violations = described_class.where(constant_name: "Beekeeping::HoneyProduction::Nectars").map(&:class_name)

      expect(violations).to eq(["::Beekeeping::HoneyProduction::Nectars"])
    end

    it "keeps the files that all parses, so each query parses a file only once" do
      expect(described_class.where(privacy: true).file_cache).to equal(described_class.all.file_cache)
    end
  end

  describe "#empty? and #any?" do
    it "returns true for empty? when there are no violations" do
      empty_violations = described_class.new([])
      expect(empty_violations.empty?).to be true
      expect(empty_violations.any?).to be false
    end

    it "returns false for empty? when there are violations" do
      expect(described_class.all.empty?).to be false
      expect(described_class.all.any?).to be true
    end
  end

  describe "#inspect" do
    it "returns a string representation of an empty collection" do
      violations = described_class.new([])
      expect(violations.inspect).to eq("#<#{described_class.name} []>")
    end

    it "returns a string representation of a collection with violations" do
      violations = described_class.all
      expect(violations.inspect).to eq("#<#{described_class.name} [\n#{described_class.all.map(&:inspect).join("\n")}\n]>")
    end
  end

  describe "#anonymous_sources_with_locations" do
    it "can get anonymized sources with their file locations" do
      # { constant => { violating code shape => [where it happened] } }
      expect(described_class.all.anonymous_sources_with_locations).to eq(
        {
          "::Backfills::BackfillPollinationCoveredPeriodDates" => {
            "Backfills::BackfillPollinationCoveredPeriodDates.run!" => [
              "db/data/20210309211702_backfill_pollination_covered_period_dates.rb:3",
            ],
          },
          "::Mutations::HoneyProduction::SaveNectar" => {
            "Mutations::HoneyProduction::SaveNectar" => [
              "packs/hivemind_subgraph/app/lib/objects/mutation.rb:1",
            ],
          },
          "::HoneyProductionNectar" => {
            "HoneyProductionNectar.as_of_now.find_by(apiary_id: _)" => [
              "packs/hive_graphql_concerns/app/public/objects/apiary.rb:3",
            ],
          },
          "::HoneyProductionNectarPollinationInfo" => {
            "HoneyProductionNectarPollinationInfo.where(apiary_id: _).where.not(nectar_amount: _).exists?" => [
              # Privacy _and_ dependency violations both apply to the same line. This is intentional
              "packs/beehive_health_metrics/app/controllers/worker_bee_efficiency_controller.rb:6",
              "packs/beehive_health_metrics/app/controllers/worker_bee_efficiency_controller.rb:6",
            ],
          },
          "::Beekeeping::HoneyProduction::Nectars" => {
            "Beekeeping::HoneyProduction::Nectars.nectar_status_for(apiary_id: _)" => [
              "packs/hive_graphql_concerns/app/public/objects/apiary.rb:7",
            ],
          },
        }
      )
    end
  end

  describe "#sources_with_contexts" do
    it "shows the given number of lines around each source" do
      contexts = described_class.all.sources_with_contexts(start_offset: 1, end_offset: 0)

      expect(contexts["::Backfills::BackfillPollinationCoveredPeriodDates"]).to eq(
        "Backfills::BackfillPollinationCoveredPeriodDates.run!" => [
          <<~CONTEXT,
            > db/data/20210309211702_backfill_pollination_covered_period_dates.rb:3 (L2..3)

            def up
              Backfills::BackfillPollinationCoveredPeriodDates.run!
          CONTEXT
        ]
      )
    end
  end
end

RSpec.describe QueryPackwerk::Violations do
  include_context "referenced packs"

  describe ".where" do
    it "finds the violations of a pack with an owner" do
      expect(described_class.where(owned: true).map { |violation| violation.consuming_pack.name }).to contain_exactly(
        "packs/hive_dashboard", "packs/apiary_reports"
      )
      expect(described_class.where(owned: false)).to be_empty
    end
  end
end
