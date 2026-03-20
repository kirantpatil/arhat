class CreateLots < ActiveRecord::Migration[8.0]
  def change
    create_table :lots do |t|
      t.references :farmer,      null: false
      t.string     :lot_number,  null: false
      t.date       :arrival_date, null: false
      t.string     :status,      null: false, default: "arrived"
      t.string     :vehicle_number
      t.string     :driver_name
      t.string     :source_market             # where farmer brought from
      t.decimal    :advance_paid, precision: 10, scale: 2
      t.text       :notes
      t.timestamps
    end

    add_index :lots, :farmer_id
    add_index :lots, :lot_number
    add_index :lots, :status
    add_index :lots, :arrival_date
    add_index :lots, [:farmer_id, :lot_number], unique: true
  end
end
