class CreateEstimates < ActiveRecord::Migration[8.0]
  def change
    create_table :estimates do |t|
      t.references :project, null: false, foreign_key: true
      t.integer :subtotal_cents
      t.integer :total_cents
      t.string :currency

      t.timestamps
    end
  end
end
