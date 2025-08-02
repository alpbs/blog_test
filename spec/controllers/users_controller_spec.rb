require 'rails_helper'
require './spec/shered_contexts/user_data.rb'

describe UsersController, type: :controller do
  describe 'POST #create' do
    context 'when username is provided' do
      include_context 'user data'

      it 'starts user import job and returns accepted status' do
        expect {
          post 'create', params: { username: username }
        }.to have_enqueued_job(ImportUserJob).with(username)

        expect(response).to have_http_status(:accepted)
        expect(response.body).to include("User import started for #{username}")
      end
    end

    context 'when username is blank' do
      it 'returns unprocessable entity status with error message' do
        post 'create', params: { username: '' }

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Username is required")
      end
    end

    context 'when an error occurs' do
      before do
        allow(ImportUserJob).to receive(:perform_later).and_raise(StandardError.new("Import failed"))
      end

      it 'logs the error and returns internal server error status' do
        post 'create', params: { username: 'testuser' }

        expect(response).to have_http_status(:internal_server_error)
        expect(response.body).to include("Import failed")
      end
    end
  end

  describe 'GET #show' do
    let(:user) { create(:user) }
    let(:report_data) { { "lote1": {} } }
    
    before do
      allow(User).to receive(:find).with(user.id.to_s).and_return(user)
      allow(PostCommentsReportService).to receive(:new).with(user: user).and_return(double(generate_report: report_data))
    end

    it 'returns user post comments report' do
      get 'show', params: { user_id: user.id }

      expect(response).to have_http_status(:ok)
    end

    it 'handles errors gracefully' do
      allow(PostCommentsReportService).to receive(:new).and_raise(StandardError.new("Report generation failed"))

      get 'show', params: { user_id: user.id }

      expect(response).to have_http_status(:internal_server_error)
      expect(response.body).to include("Report generation failed")
    end
  end
end