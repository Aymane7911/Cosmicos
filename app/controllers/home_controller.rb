# app/controllers/home_controller.rb
class HomeController < ApplicationController
  def index
    @upcoming_events = AstronomyEvent.upcoming.limit(6)
  end
  
  def about
  end
end