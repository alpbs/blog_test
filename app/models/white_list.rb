class WhiteList < ApplicationRecord
  after_save :process_post_comments
  after_destroy :process_post_comments

  def process_post_comments
    ApprovalPostCommentsJob.perform_later(state: 'novo')
    ApprovalPostCommentsJob.perform_later(state: 'rejeitado')
    ApprovalPostCommentsJob.perform_later(state: 'aprovado')
  end
end
