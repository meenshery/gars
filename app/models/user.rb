class User < ApplicationRecord
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable,
         authentication_keys: [:login]

  attr_accessor :login

  has_one :profile, dependent: :destroy
  has_one_attached :avatar_image

  validate :complete_avatar_preset

  has_one :invite,
          class_name: "Invite",
          foreign_key: :invitee_id,
          dependent: :nullify

  has_many :invites,
           class_name: "Invite",
           foreign_key: :inviter_id,
           dependent: :destroy

  has_many :collections, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :post_reactions, dependent: :destroy
  has_many :comment_likes, dependent: :destroy
  has_many :post_reports, dependent: :destroy

  has_many :suggested_relations,
           class_name: "GameRelation",
           foreign_key: :created_by_user_id,
           dependent: :nullify

  validates :username,
            presence: true,
            uniqueness: true,
            format: {
              without: /@/,
              message: "не должен содержать @"
            }

  normalizes :username, with: ->(username) { username.strip }

  after_create :saved_collection

  def admin?
    role == "admin"
  end

  def saved_collection
    collections.find_or_create_by!(collection_type: "saved") do |collection|
      collection.title = "Избранное"
    end
  end

  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    login = conditions.delete(:login)

    return super if login.nil?

    login = login.strip

    return nil if login.blank?

    if login.include?("@")
      where(conditions).find_by(email: login.downcase)
    else
      where(conditions).find_by(username: login)
    end
  end

  private

  def acceptable_avatar_image
    return unless avatar_image.attached?

    unless %w[image/jpeg image/png image/webp].include?(avatar_image.blob.content_type)
      errors.add(:avatar_image, "Выберите JPG, PNG или WEBP")
    end

    if avatar_image.blob.byte_size > 5.megabytes
      errors.add(:avatar_image, "Размер аватарки не должен превышать 5 МБ")
    end
  end

  def complete_avatar_preset
    return if avatar_color.nil? && avatar_character.nil?
    return if AvatarPreset.valid?(avatar_color, avatar_character)

    errors.add(:base, "Некорректная комбинация аватара")
  end
end