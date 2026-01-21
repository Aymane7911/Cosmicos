# app/services/planetary_events_service.rb
require 'astronomy-engine'

class PlanetaryEventsService
  PLANETS = [:Mercury, :Venus, :Mars, :Jupiter, :Saturn, :Uranus, :Neptune]
  
  def self.fetch_upcoming_events(years_ahead: 1)
    new.fetch_upcoming_events(years_ahead)
  end
  
  def fetch_upcoming_events(years_ahead)
    events = []
    start_time = Time.now
    end_time = start_time + years_ahead.years
    
    # Find planetary conjunctions
    events += find_conjunctions(start_time, end_time)
    
    # Find planetary oppositions
    events += find_oppositions(start_time, end_time)
    
    # Find elongations (best viewing times for Mercury and Venus)
    events += find_elongations(start_time, end_time)
    
    events
  end
  
  private
  
  def find_conjunctions(start_time, end_time)
    conjunctions = []
    
    PLANETS.each do |planet|
      search_time = start_time
      
      while search_time < end_time
        begin
          conjunction = Astronomy.search_relative_longitude(planet, 0.0, search_time)
          break if conjunction > end_time
          
          # Only add if it's a significant event (close to Earth's line of sight)
          conjunctions << {
            title: "#{planet} in Conjunction with the Sun",
            event_date: conjunction.to_date,
            description: "#{planet} will pass behind the Sun as seen from Earth, making it invisible for a period. " \
                        "Occurs on #{conjunction.strftime('%B %d, %Y at %H:%M UTC')}.",
            category: 'planetary_event',
            event_type: 'conjunction',
            external_url: "https://en.wikipedia.org/wiki/Conjunction_(astronomy)"
          }
          
          search_time = conjunction + 30.days
        rescue => e
          Rails.logger.error "Error finding conjunction for #{planet}: #{e.message}"
          break
        end
      end
    end
    
    conjunctions
  end
  
  def find_oppositions(start_time, end_time)
    oppositions = []
    
    # Only outer planets have oppositions
    [:Mars, :Jupiter, :Saturn, :Uranus, :Neptune].each do |planet|
      search_time = start_time
      
      while search_time < end_time
        begin
          opposition = Astronomy.search_relative_longitude(planet, 180.0, search_time)
          break if opposition > end_time
          
          oppositions << {
            title: "#{planet} at Opposition",
            event_date: opposition.to_date,
            description: "#{planet} will be directly opposite the Sun in the sky, appearing at its brightest and closest to Earth. " \
                        "This is the best time to observe #{planet}! Peak: #{opposition.strftime('%B %d, %Y at %H:%M UTC')}.",
            category: 'planetary_event',
            event_type: 'opposition',
            external_url: "https://en.wikipedia.org/wiki/Opposition_(astronomy)"
          }
          
          search_time = opposition + 60.days
        rescue => e
          Rails.logger.error "Error finding opposition for #{planet}: #{e.message}"
          break
        end
      end
    end
    
    oppositions
  end
  
  def find_elongations(start_time, end_time)
    elongations = []
    
    [:Mercury, :Venus].each do |planet|
      search_time = start_time
      
      while search_time < end_time
        begin
          elongation = Astronomy.search_max_elongation(planet, search_time)
          break if elongation.time > end_time
          
          visibility = elongation.visibility > 0 ? "evening" : "morning"
          angle = elongation.elongation.abs.round(1)
          
          elongations << {
            title: "#{planet} at Greatest #{visibility.capitalize} Elongation",
            event_date: elongation.time.to_date,
            description: "#{planet} will be at its greatest angular distance (#{angle}°) from the Sun in the #{visibility} sky. " \
                        "This is one of the best times to observe #{planet}! Visible in the #{visibility} sky.",
            category: 'planetary_event',
            event_type: 'elongation',
            external_url: "https://en.wikipedia.org/wiki/Elongation_(astronomy)"
          }
          
          search_time = elongation.time + 30.days
        rescue => e
          Rails.logger.error "Error finding elongation for #{planet}: #{e.message}"
          break
        end
      end
    end
    
    elongations
  end
end