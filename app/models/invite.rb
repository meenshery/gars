class Invite < ApplicationRecord
  belongs_to :access_request
  belongs_to :inviter, class_name: "User"
  belongs_to :invitee, class_name: "User", optional: true

  delegate :email, to: :access_request

  validates :access_request_id, uniqueness: true
  validates :invitee_id, uniqueness: true, allow_nil: true
  validates :token, uniqueness: true, allow_nil: true
end