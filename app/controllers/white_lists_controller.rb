class WhiteListsController < ApplicationController
  def create
    white_list_params = safe_params[:word]
    if white_list_params.blank?
      render json: { error: "White list parameters are required" }, status: :unprocessable_entity
      return
    end

    white_list = WhiteList.new(word: white_list_params)
    if white_list.save
      render json: { message: "White list created successfully" }, status: :created
    else
      render json: { error: white_list.errors.full_messages }, status: :unprocessable_entity
    end
  rescue StandardError => e
    Rails.logger.error "Error in WhiteListsController#create: #{e.message}"
    render json: { error: e.message }, status: :internal_server_error
  end

  def index
    white_lists = WhiteList.all
    render json: white_lists, status: :ok
  rescue StandardError => e
    Rails.logger.error "Error in WhiteListsController#index: #{e.message}"
    render json: { error: e.message }, status: :internal_server_error
  end

  def destroy
    white_list = WhiteList.find(params[:id])
    if white_list.destroy
      render json: { message: "White list deleted successfully" }, status: :ok
    else
      render json: { error: white_list.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "White list not found" }, status: :not_found
  rescue StandardError => e
    Rails.logger.error "Error in WhiteListsController#destroy: #{e.message}"
    render json: { error: e.message }, status: :internal_server_error
  end

  private

  def safe_params
    params.permit(:word)
  end
end
