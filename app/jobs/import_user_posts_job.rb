class ImportUserPostsJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    raise "User not found" if user.nil?

    posts_data = JsonPlaceholderService.new.fetch_user_posts(user.id)
    raise "No posts found for user #{user.username}" if posts_data.nil? || posts_data.empty?
    posts = posts_data.each_with_object([]) do |post_data, arr|
      external_id = post_data.delete("id")
      post_data.delete("userId")
      arr << Post.new(post_data.merge(user: user, external_id: external_id))
    end

    result = Post.import(posts, on_duplicate_key_ignore: true)
    if result.failed_instances.any?
      Rails.logger.error "Failed to import some posts for user #{user.username}: #{result.failed_instances.map(&:errors).join(', ')}"
    else
      user.posts.where(external_id: posts.map(&:external_id)).each do |post|
        ImportUserPostCommentsJob.perform_later(post.id)
      end
    end
  rescue StandardError => e
    Rails.logger.error "Error importing posts for user #{user.username}: #{e.message}"
  end
end
