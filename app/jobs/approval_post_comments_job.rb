class ApprovalPostCommentsJob < ApplicationJob
  queue_as :default

  def perform(state: 'novo')
    PostComment.where(state: state).find_each do |comment|
      comment.process
      comment.reject unless comment.approve
    end
  end
end
