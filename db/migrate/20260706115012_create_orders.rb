class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status
      t.decimal :total
      t.integer :payment_method_id

      t.timestamps
    end
    add_index :orders, :payment_method_id
  end
end
