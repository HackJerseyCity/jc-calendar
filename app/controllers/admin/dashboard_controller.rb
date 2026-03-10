module Admin
  class DashboardController < BaseController
    def show
      @agencies = Agency.order(:name)
      @recent_logs = ScrapeLog.recent.includes(:agency).limit(20)
      @event_count = Event.count
      @agenda_count = AgendaItem.count
    end
  end
end
