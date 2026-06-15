class CreateProductCycles < ActiveRecord::Migration[8.0]
  def change
    create_table :product_cycles do |t|
      t.references :product, null: false, foreign_key: true
      t.string :cycle, null: false
      t.date :release_date
      t.date :eol_date
      t.date :lts_date
      t.date :support_end_date
      t.string :latest_version
      t.date :latest_release_date
      t.boolean :extended_support, null: false, default: false
      t.string :link
      t.boolean :already_eol, null: false, default: false

      t.timestamps
    end
    add_index :product_cycles, [ :product_id, :cycle ], unique: true
    add_index :product_cycles, :eol_date
  end
end
