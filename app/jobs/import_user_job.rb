class ImportUserJob < ApplicationJob
  queue_as :default

  def perform(username)
    raise "Missing username" if username.nil? 
    
    user_data = JsonPlaceholderService.new.fetch_user(username)
    raise "Remote user not found" if user_data.nil?

    address_data = user_data.delete("address")
    address = Address.create!(address_data)

    company_data = user_data.delete("company")
    company = Company.create!(company_data)
    
    external_id = user_data.delete("id")
    user = User.find_or_initialize_by(username: username)
    user.assign_attributes(user_data.merge(address: address, company: company, external_id: external_id))

    if user.save
      Rails.logger.info "User #{user.username} imported successfully."
      ImportUserPostsJob.perform_later(user.id)
    else
      Rails.logger.error "Failed to import user #{user.username}: #{user.errors.full_messages.join(', ')}"
    end
  rescue StandardError => e
    Rails.logger.error "Error importing user #{username}: #{e.message}"
  end

  private

end
