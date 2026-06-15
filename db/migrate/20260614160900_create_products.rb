class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.string :category
      t.datetime :last_synced_at

      t.timestamps
    end
    add_index :products, :slug, unique: true
  end
end
