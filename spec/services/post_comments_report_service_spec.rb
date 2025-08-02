require 'rails_helper'

describe PostCommentsReportService do
  subject(:service) { described_class.new(user: user) }

  context "when generating a report for post comments" do
    let(:user) { create(:user) }
    let(:post_a) { create(:post, user: user) }
    let(:post_b) { create(:post, user: user) }

    before do
      10.times { create(:post_comment, :approved, post: post_a, lote: 'lote1') }
      5.times { create(:post_comment, :rejected, post: post_a, lote: 'lote1') }
      20.times { create(:post_comment, :new, post: post_a, lote: 'lote1') }
    end

    it "returns grouped comments by lote and state" do
      report = service.generate_report
      
      expect(report.keys).to include('lote1')
    end
  end
end