class CreateNotificationLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :notification_logs do |t|
      t.references :subscription, null: false, foreign_key: true
      t.integer :threshold_days, null: false
      t.datetime :sent_at, null: false

      t.timestamps
    end
    add_index :notification_logs, [ :subscription_id, :threshold_days ], unique: true, name: "idx_notif_logs_sub_threshold"
  end
end
