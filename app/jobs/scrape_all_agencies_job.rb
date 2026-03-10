class ScrapeAllAgenciesJob < ApplicationJob
  queue_as :default

  def perform
    Agency.enabled.find_each do |agency|
      ScrapeAgencyJob.perform_later(agency.id)
    end
  end
end
