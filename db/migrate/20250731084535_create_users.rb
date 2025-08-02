class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :username, null: false
      t.string :name,  null: false
      t.integer :external_id, null: false
      t.string :email, null: false
      t.references :address, null: false, foreign_key: true
      t.string :phone
      t.string :website
      t.references :company, null: false, foreign_key: true

      t.timestamps
    end
  end
end
