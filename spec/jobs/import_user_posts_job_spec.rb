require 'rails_helper'

RSpec.describe ImportUserPostsJob, type: :job do
  context "Given a user id" do
    let(:user) { create(:user) }
    let(:user_posts) do
      [
        {
          "id": 1,
          "title": "sunt aut facere repellat provident occaecati excepturi optio reprehenderit",
          "body": "quia et suscipit\nsuscipit...",
          "userId": user.id
        }.with_indifferent_access,
        {
          "id": 2,
          "title": "qui est esse",
          "body": "est rerum tempore vitae\nsequi sint...",
          "userId": user.id,
        }.with_indifferent_access
      ]
    end

    before do
      mock_service = instance_double(JsonPlaceholderService)
      allow(JsonPlaceholderService).to receive(:new).and_return(mock_service)
      allow(mock_service).to receive(:fetch_user_posts).with(user.id).and_return(user_posts)
    end

    it "imports user posts successfully" do
      expect { ImportUserPostsJob.perform_now(user.id) }.not_to raise_error

      user.reload
      expect(user.posts.count).to eq(2)
      expect(user.posts.first.title).to eq(user_posts.first["title"])
    end
  end
end