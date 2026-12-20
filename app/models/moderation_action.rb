class ModerationAction < ApplicationRecord
  REASONS = {
    "spam" => "Спам",
    "hate_speech" => "Хейтспитч",
    "other" => "Другая причина"
  }.freeze

  belongs_to :moderator, class_name: "User"

  validates :post_id, presence: true
  validates :reason, inclusion: { in: REASONS.keys }
  validates :comment, length: { maximum: 1000 }
  validates :comment, presence: true, if: -> { reason == "other" }
end