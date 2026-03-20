class CreateTenants < ActiveRecord::Migration[8.0]
  def change
    create_table :tenants do |t|
      t.string  :name,            null: false
      t.string  :slug,            null: false
      t.string  :role,            null: false   # commission_agent | trader | cold_storage
      t.string  :email,           null: false
      t.string  :phone,           null: false
      t.string  :address
      t.string  :password_digest, null: false
      t.boolean :active,          default: true, null: false
      t.timestamps
    end

    add_index :tenants, :slug,  unique: true
    add_index :tenants, :email, unique: true
    add_index :tenants, :role
  end
end
