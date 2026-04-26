# frozen_string_literal: true

class AddRoleToUsers < ActiveRecord::Migration[8.0]
  def change
    create_enum :roles, ["user", "admin"]

    add_column :users, :role, :enum,
      enum_type: :roles,
      default: "user",
      null: false
  end
end
