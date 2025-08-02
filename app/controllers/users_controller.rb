class UsersController < ApplicationController

  def create
    username = safe_params[:username]
    if username.blank?
      render json: { error: "Username is required" }, status: :unprocessable_entity
      return
    end

    ImportUserJob.perform_later(username)
    render json: { message: "User import started for #{username}" }, status: :accepted
  rescue StandardError => e
    Rails.logger.error "Error in UsersController#create: #{e.message}"
    render json: { error: e.message }, status: :internal_server_error
  end

  def show
    user = User.find(params[:user_id])
    if user
      post_comments_report = PostCommentsReportService.new(user: user).generate_report

      render json: post_comments_report, status: :ok
    else
      render json: { error: "User not found" }, status: :not_found
    end
  rescue StandardError => e
    Rails.logger.error "Error in UsersController#show: #{e.message}"
    render json: { error: e.message }, status: :internal_server_error
  end

  private

  def safe_params
    params.permit(:username)
  end
end