class CreateAstronomyEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :astronomy_events do |t|
      t.string :title
      t.datetime :event_date
      t.text :description
      t.string :event_type
      t.string :image_url
      t.string :external_url

      t.timestamps
    end
  end
end
