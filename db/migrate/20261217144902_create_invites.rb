class CreateInvites < ActiveRecord::Migration[8.1]
  def change
    create_table :invites do |t|
      t.references :access_request,
                   null: false,
                   foreign_key: true,
                   index: { unique: true }

      t.references :inviter,
                   null: false,
                   foreign_key: { to_table: :users }

      t.references :invitee,
                   null: true,
                   foreign_key: { to_table: :users },
                   index: { unique: true }

      t.string :token

      t.timestamps
    end

    add_index :invites, :token, unique: true
  end
end