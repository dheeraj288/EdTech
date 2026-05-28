require 'rails_helper'

RSpec.describe BxBlockDashboard::Candidate, type: :model do
  describe "Class Methods" do
    describe ".table_name_prefix" do
      it "returns the correct table name prefix" do
        expect(BxBlockDashboard::Candidate.table_name_prefix).to eq("bx_block_dashboard_")
      end
    end
  end

  describe "#sub_attributres" do
    let(:expected_result) do
      [
        {
          type: "Interview with client",
          quantity: "100"
        },
        {
          type: "Submitted for feedback",
          quantity: "70"
        },
        {
          type: "Candidates expecting offer",
          quantity: "50"
        },
        {
          type: "Candidates accepted",
          quantity: "40"
        }
      ]
    end

    it "returns the correct sub attributes" do
      candidate = BxBlockDashboard::Candidate.new
      expect(candidate.sub_attributres).to eq(expected_result)
    end
  end
end
