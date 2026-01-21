# app/jobs/refresh_events_job.rb
class RefreshEventsJob < ApplicationJob
  queue_as :default

  def perform
    # Clear old events
    AstronomyEvent.where("event_date < ?", Date.today).delete_all
    
    # Fetch eclipses (2 years ahead)
    eclipse_events = EclipseCalculatorService.fetch_upcoming_eclipses(years_ahead: 2)
    save_events(eclipse_events)
    
    # Fetch planetary events (1 year ahead)
    planetary_events = PlanetaryEventsService.fetch_upcoming_events(years_ahead: 1)
    save_events(planetary_events)
    
    # Fetch Near Earth Objects from NASA API (if you have this)
    # fetch_nasa_neo_events
    
    Rails.logger.info "Successfully refreshed #{eclipse_events.count + planetary_events.count} astronomical events"
  end
  
  private
  
  def save_events(events)
    events.each do |event_data|
      # Avoid duplicates by checking title and date
      existing_event = AstronomyEvent.find_by(
        title: event_data[:title],
        event_date: event_data[:event_date]
      )
      
      if existing_event
        existing_event.update(event_data)
      else
        AstronomyEvent.create(event_data)
      end
    end
  rescue => e
    Rails.logger.error "Error saving events: #{e.message}"
  end
  
  # Optional: Keep your NASA NEO API if you have it
  def fetch_nasa_neo_events
    # Your existing NASA API code for Near Earth Objects
    # Example:
    # nasa_service = NasaApiService.new
    # neo_events = nasa_service.fetch_near_earth_objects
    # save_events(neo_events)
  end
end