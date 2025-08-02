require 'rails_helper'
require './spec/shered_contexts/user_data.rb'

RSpec.describe ImportUserJob, type: :job do
  context "Given a valid username" do
    include_context 'user data'

    before do
      mock_service = instance_double(JsonPlaceholderService)
      allow(JsonPlaceholderService).to receive(:new).and_return(mock_service)
      allow(mock_service).to receive(:fetch_user).with(username).and_return(user_data)
      allow(ImportUserPostsJob).to receive(:perform_later)
    end

    it "imports the user successfully" do
      expect { ImportUserJob.perform_now(username) }.not_to raise_error

      user = User.find_by(username: username)
      expect(user).not_to be_nil
      expect(user.name).to eq("Leanne Graham")
    end
  end
end
