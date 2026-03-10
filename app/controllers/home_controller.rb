class HomeController < ApplicationController
  def index
    @upcoming_events = Event.upcoming.includes(:agency).limit(20)
    @recent_agendas = AgendaItem.recent.includes(:agency).limit(10)
    @agencies = Agency.order(:name)
  end
end
