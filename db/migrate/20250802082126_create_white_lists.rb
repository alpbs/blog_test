class CreateWhiteLists < ActiveRecord::Migration[8.0]
  def change
    create_table :white_lists do |t|
      t.string :word

      t.timestamps
    end
  end
end
