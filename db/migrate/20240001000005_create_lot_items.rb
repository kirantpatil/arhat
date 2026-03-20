class CreateLotItems < ActiveRecord::Migration[8.0]
  def change
    create_table :lot_items do |t|
      t.references :lot,      null: false
      t.string     :variety,  null: false    # KDL, DABBI, TEJA, 5531, LAALI, DB, RUDRA, 2043
      t.string     :grade,    null: false    # FAQ, A, B, C, REJECT
      t.integer    :bags,     null: false
      t.decimal    :weight_kg, precision: 10, scale: 2
      t.decimal    :rate_per_kg, precision: 8, scale: 2   # optional — set at sale
      t.text       :notes
      t.timestamps
    end

    add_index :lot_items, :lot_id
    add_index :lot_items, :variety
    add_index :lot_items, :grade
  end
end
