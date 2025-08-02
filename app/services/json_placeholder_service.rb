class JsonPlaceholderService
  def initialize(url="https://jsonplaceholder.typicode.com/")
    @url = url 
  end

  def fetch_user(username)
    raise "Missing username" if username.nil?

    fetch("users?username=#{username}").first
  rescue StandardError => e
    Rails.logger.error "Error fetching user #{username}: #{e.message}" 
  end

  def fetch_user_posts(user_id)
    raise "Missing user_id" if user_id.nil?

    fetch("users/#{user_id}/posts")
  rescue StandardError => e
    Rails.logger.error "Error fetching posts for user #{user_id}: #{e.message}"
  end

  def fetch_post_comments(post_id)
    raise "Missing post_id" if post_id.nil?

    fetch("posts/#{post_id}/comments")
  rescue StandardError => e
    Rails.logger.error "Error fetching comments for post #{post_id}: #{e.message}"
  end

  private

  def fetch(endpoint)
    response = Faraday.get("#{@url}/#{endpoint}")
    raise "Failed to fetch data from #{endpoint}" unless response.success?

    JSON.parse(response.body)
  rescue JSON::ParserError => e
    Rails.logger.error "JSON parsing error: #{e.message}"
    nil
  end
end