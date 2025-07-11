class CreateEstimateTemplates < ActiveRecord::Migration[8.0]
  def change
    create_table :estimate_templates do |t|
      t.string :name
      t.text :description
      t.string :category
      t.json :template_data
      t.boolean :is_active

      t.timestamps
    end
  end
end
