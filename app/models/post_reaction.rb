class PostReaction < ApplicationRecord
  belongs_to :post
  belongs_to :user

  validates :value, inclusion: { in: [-1, 1] }
end