class AddNotificationsConsentToAccessRequests < ActiveRecord::Migration[8.1]
  def change
    add_column :access_requests, :notifications_consent,
               :boolean, default: false, null: false
  end
end