class Post < ApplicationRecord
  STATUSES = %w[draft review published].freeze
  CATEGORIES = %w[Мемы Творчество Отзывы Гайды Новинки].freeze
  PUBLICATION_ZONE = "Moscow"
  IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_IMAGES = 10

  belongs_to :user

  has_one_attached :cover
  has_many_attached :images

  has_many :comments, dependent: :destroy
  has_many :post_reactions, dependent: :destroy
  has_many :post_reports, dependent: :destroy

  attr_accessor :scheduled_at

  scope :published, -> {
    where(status: "published")
      .where("published_at <= ?", Time.current)
  }

  scope :scheduled, -> {
    where(status: "published")
      .where("published_at > ?", Time.current)
  }

  before_validation :derive_title
  before_validation :apply_publication_time, unless: -> { scheduled_at.nil? }

  validates :title, presence: { message: "заголовок" }
  validates :body, presence: { message: "текст" }
  validates :category, inclusion: { in: CATEGORIES, message: "выберите тему" }
  validates :status, inclusion: { in: STATUSES, message: "статус" }

  validates :published_at, presence: true, if: -> { status == "published" }

  validate :acceptable_cover
  validate :acceptable_images

  def published?
    status == "published" &&
      published_at.present? &&
      published_at <= Time.current
  end

  def scheduled?
    status == "published" &&
      published_at.present? &&
      published_at > Time.current
  end

  def already_published?
    persisted? &&
      status_in_database == "published" &&
      published_at_in_database.present? &&
      published_at_in_database <= Time.current
  end

  def schedule_field_value
    return scheduled_at unless scheduled_at.nil?

    if scheduled?
      published_at.in_time_zone(PUBLICATION_ZONE)
        .strftime("%Y-%m-%dT%H:%M")
    end
  end

  def likes_count
    post_reactions.count { |reaction| reaction.value == 1 }
  end

  def dislikes_count
    post_reactions.count { |reaction| reaction.value == -1 }
  end

  private

  def derive_title
    previous_excerpt = body_in_database.to_s.squish.truncate(80)

    if title.blank? || title == previous_excerpt
      self.title = body.to_s.squish.truncate(80)
    end
  end

  def apply_publication_time
    if already_published?
      self.published_at = published_at_in_database

      if scheduled_at.present?
        errors.add(:scheduled_at, "нельзя перенести уже опубликованный пост")
      end

      return
    end

    if scheduled_at.blank?
      self.published_at = Time.current

      return
    end

    zone = Time.find_zone!(PUBLICATION_ZONE)
    time = zone.strptime(scheduled_at, "%Y-%m-%dT%H:%M")

    if time.strftime("%Y-%m-%dT%H:%M") != scheduled_at ||
        time <= Time.current
      errors.add(:scheduled_at, "укажите дату и время в будущем")

      return
    end

    self.published_at = time
  rescue ArgumentError
    errors.add(:scheduled_at, "укажите корректную дату и время")
  end

  def acceptable_cover
    return unless cover.attached?

    validate_image(cover.blob, :cover)
  end

  def acceptable_images
    if images.size > MAX_IMAGES
      errors.add(:images, "не больше #{MAX_IMAGES} изображений")
    end

    images.each do |image|
      validate_image(image.blob, :images)
    end
  end

  def validate_image(blob, attribute)
    unless IMAGE_TYPES.include?(blob.content_type)
      errors.add(attribute, "JPG, PNG или WEBP")
    end

    if blob.byte_size > 10.megabytes
      errors.add(attribute, "не больше 10 МБ на изображение")
    end
  end
end