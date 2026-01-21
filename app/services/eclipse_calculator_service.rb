# app/services/eclipse_calculator_service.rb
require 'astronomy-engine'

class EclipseCalculatorService
  def self.fetch_upcoming_eclipses(years_ahead: 2)
    new.fetch_upcoming_eclipses(years_ahead)
  end
  
  def fetch_upcoming_eclipses(years_ahead)
    events = []
    start_time = Time.now
    end_time = start_time + years_ahead.years
    
    # Find lunar eclipses
    events += find_lunar_eclipses(start_time, end_time)
    
    # Find solar eclipses
    events += find_solar_eclipses(start_time, end_time)
    
    events
  end
  
  private
  
  def find_lunar_eclipses(start_time, end_time)
    eclipses = []
    search_time = start_time
    
    while search_time < end_time
      begin
        eclipse = Astronomy.search_lunar_eclipse(search_time)
        break if eclipse.peak > end_time
        
        eclipses << {
          title: lunar_eclipse_title(eclipse),
          event_date: eclipse.peak.to_date,
          description: lunar_eclipse_description(eclipse),
          category: 'eclipse',
          event_type: 'lunar_eclipse',
          external_url: 'https://eclipse.gsfc.nasa.gov/lunar.html'
        }
        
        # Search for next eclipse after this one
        search_time = eclipse.peak + 1.day
      rescue => e
        Rails.logger.error "Error finding lunar eclipse: #{e.message}"
        break
      end
    end
    
    eclipses
  end
  
  def find_solar_eclipses(start_time, end_time)
    eclipses = []
    search_time = start_time
    
    while search_time < end_time
      begin
        eclipse = Astronomy.search_global_solar_eclipse(search_time)
        break if eclipse.peak > end_time
        
        eclipses << {
          title: solar_eclipse_title(eclipse),
          event_date: eclipse.peak.to_date,
          description: solar_eclipse_description(eclipse),
          category: 'eclipse',
          event_type: 'solar_eclipse',
          external_url: 'https://eclipse.gsfc.nasa.gov/solar.html'
        }
        
        # Search for next eclipse after this one
        search_time = eclipse.peak + 1.day
      rescue => e
        Rails.logger.error "Error finding solar eclipse: #{e.message}"
        break
      end
    end
    
    eclipses
  end
  
  def lunar_eclipse_title(eclipse)
    kind = case eclipse.kind
    when :penumbral then "Penumbral"
    when :partial then "Partial"
    when :total then "Total"
    else "Lunar"
    end
    
    "#{kind} Lunar Eclipse"
  end
  
  def lunar_eclipse_description(eclipse)
    kind = case eclipse.kind
    when :penumbral
      "A subtle eclipse where the Moon passes through Earth's penumbral shadow. The Moon will appear slightly darker."
    when :partial
      "The Moon will pass partially through Earth's umbral shadow, appearing partially darkened."
    when :total
      "The Moon will pass completely through Earth's umbral shadow, appearing reddish or copper-colored (Blood Moon)."
    else
      "A lunar eclipse event."
    end
    
    "#{kind} Occurs on #{eclipse.peak.strftime('%B %d, %Y at %H:%M UTC')}. " \
    "Duration: approximately #{(eclipse.sd_total || 0).round} minutes."
  end
  
  def solar_eclipse_title(eclipse)
    kind = case eclipse.kind
    when :partial then "Partial"
    when :annular then "Annular"
    when :total then "Total"
    when :hybrid then "Hybrid"
    else "Solar"
    end
    
    "#{kind} Solar Eclipse"
  end
  
  def solar_eclipse_description(eclipse)
    kind = case eclipse.kind
    when :partial
      "The Moon will partially cover the Sun as seen from certain locations on Earth."
    when :annular
      "The Moon will appear smaller than the Sun, creating a brilliant 'ring of fire' effect."
    when :total
      "The Moon will completely cover the Sun, revealing the solar corona in a spectacular display."
    when :hybrid
      "A rare eclipse that appears as total from some locations and annular from others."
    else
      "A solar eclipse event."
    end
    
    "#{kind} Peak time: #{eclipse.peak.strftime('%B %d, %Y at %H:%M UTC')}. " \
    "⚠️ Never look directly at the Sun during an eclipse without proper eye protection!"
  end
end