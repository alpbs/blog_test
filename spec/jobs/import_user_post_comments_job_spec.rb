require 'rails_helper'

RSpec.describe ImportUserPostCommentsJob, type: :job do
  context "Given a post id" do
    let(:user) { create(:user) }
    let(:post) { create(:post, user: user) }
    let(:comments_data) do
      [{
        "postId": 1,
        "id": 1,
        "name": "id labore ex et quam laborum",
        "email": "Eliseo@gardner.biz",
        "body": "laudantium enim quasi est quidem magnam voluptate ipsam eos\ntempora quo necessitatibus\ndolor quam autem quasi\nreiciendis et nam sapiente accusantium"
      }.with_indifferent_access,
      {
        "postId": 1,
        "id": 2,
        "name": "quo vero reiciendis velit similique earum",
        "email": "Jayne_Kuhic@sydney.com",
        "body": "est natus enim nihil est dolore omnis voluptatem numquam\net omnis occaecati quod ullam at\nvoluptatem error expedita pariatur\nnihil sint nostrum voluptatem reiciendis et"
      }.with_indifferent_access]
    end
  
    before do
      mock_service = instance_double(JsonPlaceholderService)
      allow(JsonPlaceholderService).to receive(:new).and_return(mock_service)
      allow(mock_service).to receive(:fetch_post_comments).with(post.id).and_return(comments_data)
    end

    it "imports post comments successfully" do
      expect { ImportUserPostCommentsJob.perform_now(post.id) }.not_to raise_error

      post.reload
      expect(post.post_comments.count).to eq(2)
      expect(post.post_comments.first.name).to eq(comments_data.first["name"])
      expect(post.post_comments.first.state).to eq("novo")
    end
  end
end
