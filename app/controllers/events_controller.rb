# app/controllers/events_controller.rb
class EventsController < ApplicationController
  def index
    all_events = AstronomyEvent.upcoming.order(:event_date)
    
    # Categorize events
    @eclipses = all_events.where("LOWER(title) LIKE ? OR LOWER(description) LIKE ? OR event_type = ?", 
                                  '%eclipse%', '%eclipse%', 'lunar_eclipse')
                          .or(all_events.where(event_type: 'solar_eclipse'))
    
    @transits = all_events.where("LOWER(title) LIKE ? OR LOWER(description) LIKE ?", 
                                  '%opposition%', '%elongation%')
                          .or(all_events.where(event_type: ['opposition', 'elongation', 'conjunction']))
    
    @near_earth_objects = all_events.where("LOWER(title) LIKE ? OR LOWER(description) LIKE ?", 
                                           '%near earth%', '%asteroid%')
                                    .or(all_events.where("LOWER(title) LIKE ?", '%neo%'))
                                    .or(all_events.where("LOWER(title) LIKE ?", '%comet%'))
    
    # Get uncategorized events
    categorized_ids = (@eclipses.pluck(:id) + @transits.pluck(:id) + @near_earth_objects.pluck(:id)).uniq
    @other_events = all_events.where.not(id: categorized_ids)
  end
  
  def refresh
    RefreshEventsJob.perform_now
    
    respond_to do |format|
      format.turbo_stream do
        # Refresh all categories
        all_events = AstronomyEvent.upcoming.order(:event_date)
        
        @eclipses = all_events.where("LOWER(title) LIKE ? OR event_type IN (?)", 
                                      '%eclipse%', ['lunar_eclipse', 'solar_eclipse'])
        @transits = all_events.where(event_type: ['opposition', 'elongation', 'conjunction'])
        @near_earth_objects = all_events.where("LOWER(title) LIKE ?", '%asteroid%')
                                        .or(all_events.where("LOWER(title) LIKE ?", '%comet%'))
        
        render turbo_stream: [
          turbo_stream.replace('eclipses-section', partial: 'events/category_list', locals: { events: @eclipses }),
          turbo_stream.replace('transits-section', partial: 'events/category_list', locals: { events: @transits }),
          turbo_stream.replace('neo-section', partial: 'events/category_list', locals: { events: @near_earth_objects })
        ]
      end
      format.html { redirect_to events_path, notice: 'Events refreshed successfully!' }
    end
  end
end