class Comment < ApplicationRecord
  belongs_to :post
  belongs_to :user

  has_many :comment_likes, dependent: :destroy
  has_one_attached :image

  before_validation :normalize_body

  validates :body, presence: true, unless: -> { image.attached? }

  validate :acceptable_image

  def likes_count
    comment_likes.count { |reaction| reaction.value == 1 }
  end

  def dislikes_count
    comment_likes.count { |reaction| reaction.value == -1 }
  end

  private

  def normalize_body
    self.body = body.to_s
  end

  def acceptable_image
    return unless image.attached?

    unless %w[image/jpeg image/png image/webp].include?(image.blob.content_type)
      errors.add(:image, "Выберите JPG, PNG или WEBP")
    end

    if image.blob.byte_size > 10.megabytes
      errors.add(:image, "Изображение должно быть не больше 10 МБ")
    end
  end
end