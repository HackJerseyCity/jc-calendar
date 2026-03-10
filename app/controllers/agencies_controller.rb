class AgenciesController < ApplicationController
  def show
    @agency = Agency.find_by!(slug: params[:id])
    @upcoming_events = @agency.upcoming_events.limit(20)
    @recent_agendas = @agency.recent_agendas(20)
  end
end
