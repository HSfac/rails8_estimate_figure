class CreateRequirements < ActiveRecord::Migration[8.0]
  def change
    create_table :requirements do |t|
      t.references :project, null: false, foreign_key: true
      t.text :description
      t.jsonb :gpt_modules

      t.timestamps
    end
  end
end
