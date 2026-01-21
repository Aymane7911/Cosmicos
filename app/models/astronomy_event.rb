# app/models/astronomy_event.rb
class AstronomyEvent < ApplicationRecord
  validates :title, :event_date, presence: true
  
  scope :upcoming, -> { where('event_date >= ?', Time.current).order(:event_date) }
  scope :recent, -> { order(created_at: :desc).limit(10) }
end