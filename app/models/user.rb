class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :profile, dependent: :destroy
  has_many :collections, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :posts, dependent: :destroy
  has_many :suggested_relations,
           class_name: "GameRelation",
           foreign_key: :created_by_user_id,
           dependent: :nullify

  validates :username, presence: true, uniqueness: true

  def admin?
    role == "admin"
  end

  def saved_collection
    collections.find_or_create_by!(collection_type: "saved") do |collection|
      collection.title = "Сохранённые"
    end
  end
end