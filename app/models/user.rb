class User < ApplicationRecord
  belongs_to :address
  belongs_to :company
  has_many :posts, dependent: :destroy

  accepts_nested_attributes_for :address, :company
end
