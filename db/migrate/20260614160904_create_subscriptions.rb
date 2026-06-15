class CreateSubscriptions < ActiveRecord::Migration[8.0]
  def change
    create_table :subscriptions do |t|
      t.references :team, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :product_cycle, null: false, foreign_key: true
      t.string :note

      t.timestamps
    end
    add_index :subscriptions, [ :team_id, :product_cycle_id ], unique: true
  end
end
