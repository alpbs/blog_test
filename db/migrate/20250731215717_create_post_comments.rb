class CreatePostComments < ActiveRecord::Migration[8.0]
  def change
    create_table :post_comments do |t|
      t.references :post, null: false, foreign_key: true
      t.integer :external_id, null: false
      t.string :name
      t.string :email
      t.string :body
      t.string :state
      t.string :translated_body
      t.string :lote

      t.timestamps
    end
  end
end
