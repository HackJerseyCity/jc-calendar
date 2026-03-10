module Admin
  class AgenciesController < BaseController
    before_action :set_agency, only: [:show, :edit, :update, :scrape_now]

    def index
      @agencies = Agency.order(:name)
    end

    def show
      @scrape_logs = @agency.scrape_logs.recent.limit(20)
      @event_count = @agency.events.count
      @agenda_count = @agency.agenda_items.count
    end

    def new
      @agency = Agency.new
    end

    def create
      @agency = Agency.new(agency_params)
      if @agency.save
        redirect_to admin_agency_path(@agency), notice: "Agency created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @agency.update(agency_params)
        redirect_to admin_agency_path(@agency), notice: "Agency updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def scrape_now
      ScrapeAgencyJob.perform_later(@agency.id)
      redirect_to admin_agency_path(@agency), notice: "Scrape job enqueued for #{@agency.name}."
    end

    private

    def set_agency
      @agency = Agency.find_by!(slug: params[:id])
    end

    def agency_params
      params.require(:agency).permit(:name, :url, :calendar_url, :documents_url, :scrape_enabled)
    end
  end
end
