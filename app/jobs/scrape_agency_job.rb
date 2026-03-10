class ScrapeAgencyJob < ApplicationJob
  queue_as :default

  def perform(agency_id, job_type: "all")
    agency = Agency.find(agency_id)
    scraper = agency.scraper_class&.new(agency)

    unless scraper
      Rails.logger.warn("[ScrapeAgencyJob] No scraper found for #{agency.name}")
      return
    end

    scraper.scrape_events if job_type.in?(%w[all events])
    scraper.scrape_documents if job_type.in?(%w[all documents])
  end
end
