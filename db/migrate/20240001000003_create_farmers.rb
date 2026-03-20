class CreateFarmers < ActiveRecord::Migration[8.0]
  def change
    create_table :farmers do |t|
      t.string  :name,           null: false
      t.string  :phone,          null: false
      t.string  :aadhaar_last4                  # last 4 digits only (privacy)
      t.string  :address
      t.string  :village,        null: false
      t.string  :taluk
      t.string  :district
      t.string  :bank_account
      t.string  :ifsc
      t.text    :notes
      t.boolean :active,         default: true, null: false
      t.timestamps
    end

    add_index :farmers, :name
    add_index :farmers, :phone
    add_index :farmers, :village
  end
end
