class User < ApplicationRecord
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable,
         authentication_keys: [:login]

  attr_accessor :login

  has_one :profile, dependent: :destroy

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

  def admin?
    role == "admin"
  end

  def saved_collection
    collections.find_or_create_by!(collection_type: "saved") do |collection|
      collection.title = "Сохранённые"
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
end