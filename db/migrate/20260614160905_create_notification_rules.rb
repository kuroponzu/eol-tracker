class CreateNotificationRules < ActiveRecord::Migration[8.0]
  def change
    create_table :notification_rules do |t|
      t.references :team, null: false, foreign_key: true, index: { unique: true }
      t.text :thresholds_days, null: false, default: "[60,30,14,7]"
      t.text :recipient_emails, null: false, default: "[]"

      t.timestamps
    end
  end
end
