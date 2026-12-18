class CreateAccessRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :access_requests do |t|
      t.string :email, null: false
      t.boolean :personal_data_consent, default: false, null: false

      t.timestamps
    end

    add_index :access_requests, :email, unique: true
  end
end