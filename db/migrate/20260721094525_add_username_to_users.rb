class AddUsernameToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :username, :string

    # Devise normally creates email as NOT NULL with a default empty string.
    change_column_default :users, :email, from: "", to: nil
    change_column_null :users, :email, true

    # Remove Devise's existing email index before replacing it.
    remove_index :users, :email, if_exists: true

    # PostgreSQL partial indexes allow multiple NULL values.
    add_index :users,
              "LOWER(email)",
              unique: true,
              where: "email IS NOT NULL",
              name: "index_users_on_lower_email"

    add_index :users,
              "LOWER(username)",
              unique: true,
              where: "username IS NOT NULL",
              name: "index_users_on_lower_username"
  end
end