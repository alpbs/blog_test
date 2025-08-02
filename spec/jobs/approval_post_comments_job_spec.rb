require 'rails_helper'

RSpec.describe ApprovalPostCommentsJob, type: :job do
  let(:white_list) { ["test", "approved", "comment"] }
  let(:post) { create(:post) }
  
  context "When there are new post comments" do
    let(:new_comment) { create(:post_comment, :new, post: post, body: "This is an test and should be approved") }
    let(:approved_comment) { create(:post_comment, :approved, post: post) }

    before do
      white_list.each { |word| create(:white_list, word: word) }
      allow(DeepL).to receive(:translate).and_return(double(text: "Translated text"))
    end

    it "approves all new comments" do
      new_comment
      expect { ApprovalPostCommentsJob.perform_now }.not_to raise_error

      new_comment.reload
      expect(new_comment.state).to eq('aprovado')
      expect(PostComment.where(state: 'novo').count).to eq(0)
    end

    it "does not change already approved comments" do
      expect { ApprovalPostCommentsJob.perform_now }.not_to change { approved_comment.reload.state }
    end

    it "rejects comments that do not meet the word validation" do
      invalid_comment = create(:post_comment, :new, post: post, body: "This comment does not have enough words")
      expect { ApprovalPostCommentsJob.perform_now }.not_to raise_error

      invalid_comment.reload
      expect(invalid_comment.state).to eq('rejeitado')
      expect(invalid_comment.translated_body).to be_nil
    end
  end
end
