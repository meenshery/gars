class PostReport < ApplicationRecord
  belongs_to :post
  belongs_to :user

  validates :reason, length: { maximum: 1000 }, allow_blank: true
end