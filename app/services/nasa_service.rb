# app/services/nasa_service.rb
class NasaService
  include HTTParty
  base_uri 'https://api.nasa.gov'
  
  def initialize
    @api_key = ENV['NASA_API_KEY'] || 'DEMO_KEY'
  end
  
  def fetch_upcoming_events
    # Fetch APOD (Astronomy Picture of the Day)
    apod = get_apod
    
    # Fetch Near Earth Objects
    neo = get_near_earth_objects
    
    # Fetch Mars Rover Photos
    mars = get_mars_photos
    
    [apod, neo, mars].flatten.compact
  end
  
  private
  
  def get_apod
    response = self.class.get('/planetary/apod', query: { api_key: @api_key })
    return nil unless response.success?
    
    data = response.parsed_response
    {
      title: data['title'],
      description: data['explanation'],
      event_date: Date.parse(data['date']),
      event_type: 'apod',
      image_url: data['url'],
      external_url: data['hdurl']
    }
  rescue
    nil
  end
  
  def get_near_earth_objects
    start_date = Date.today
    end_date = start_date + 7.days
    
    response = self.class.get('/neo/rest/v1/feed', query: {
      start_date: start_date.to_s,
      end_date: end_date.to_s,
      api_key: @api_key
    })
    
    return [] unless response.success?
    
    events = []
    data = response.parsed_response
    
    data['near_earth_objects']&.each do |date, objects|
      objects.first(3).each do |obj|
        events << {
          title: "Near Earth Object: #{obj['name']}",
          description: "Diameter: #{obj.dig('estimated_diameter', 'meters', 'estimated_diameter_max')&.round(2)}m. " \
                      "Close approach: #{obj.dig('close_approach_data', 0, 'miss_distance', 'kilometers')&.to_f&.round(0)} km",
          event_date: DateTime.parse(date),
          event_type: 'neo',
          external_url: obj['nasa_jpl_url']
        }
      end
    end
    
    events
  rescue
    []
  end
  
  def get_mars_photos
    response = self.class.get('/mars-photos/api/v1/rovers/curiosity/latest_photos', 
                              query: { api_key: @api_key })
    
    return [] unless response.success?
    
    data = response.parsed_response
    photo = data['latest_photos']&.first
    
    return [] unless photo
    
    [{
      title: "Latest Mars Rover Photo",
      description: "Camera: #{photo['camera']['full_name']}. Sol: #{photo['sol']}",
      event_date: DateTime.parse(photo['earth_date']),
      event_type: 'mars',
      image_url: photo['img_src'],
      external_url: photo['img_src']
    }]
  rescue
    []
  end
end