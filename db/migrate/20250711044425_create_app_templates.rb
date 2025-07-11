class CreateAppTemplates < ActiveRecord::Migration[8.0]
  def change
    create_table :app_templates do |t|
      t.string :name
      t.text :description
      t.string :app_type
      t.jsonb :modules
      t.jsonb :features
      t.integer :estimated_hours
      t.integer :estimated_cost
      t.string :icon

      t.timestamps
    end
  end
end
