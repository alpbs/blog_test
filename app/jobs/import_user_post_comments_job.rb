class ImportUserPostCommentsJob < ApplicationJob
  queue_as :default

  def perform(post_id)
    raise "Missing post_id" if post_id.nil?

    post = Post.find_by(id: post_id)
    raise "Post not found" if post.nil?

    comments_data = JsonPlaceholderService.new.fetch_post_comments(post.id)
    raise "No comments found for post #{post.id}" if comments_data.nil? || comments_data.empty?

    lote = SecureRandom.uuid

    comments = comments_data.each_with_object([]) do |comment_data, arr|
      external_id = comment_data.delete("id")
      comment_data.delete("postId")
      arr << PostComment.new(comment_data.merge(post: post, external_id: external_id, lote: lote))
    end

    PostComment.import(comments, on_duplicate_key_ignore: true)
    ApprovalPostCommentsJob.perform_later(state: 'novo')  
  rescue StandardError => e
    Rails.logger.error "Error importing comments for post #{post.id}: #{e.message}"
  end
end
