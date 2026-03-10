module Scrapers
  class BaseScraper
    attr_reader :agency, :log

    def initialize(agency)
      @agency = agency
    end

    def scrape_events
      run_scrape("events") { fetch_events }
    end

    def scrape_documents
      run_scrape("documents") { fetch_documents }
    end

    private

    def fetch_events
      raise NotImplementedError
    end

    def fetch_documents
      raise NotImplementedError
    end

    def clean_text(str)
      return nil if str.nil?
      CGI.unescapeHTML(str).strip
    end

    def fetch_page(url)
      uri = URI(url)
      response = Net::HTTP.get_response(uri)
      raise "HTTP #{response.code} fetching #{url}" unless response.is_a?(Net::HTTPSuccess)

      Nokogiri::HTML(response.body)
    end

    def run_scrape(job_type)
      @log = agency.scrape_logs.create!(
        job_type: job_type,
        status: "running",
        started_at: Time.current
      )

      result = yield

      log.update!(
        status: "success",
        items_found: result[:found],
        items_created: result[:created],
        items_updated: result[:updated],
        finished_at: Time.current
      )

      agency.update!(last_scraped_at: Time.current)
      log
    rescue => e
      log&.update!(
        status: "error",
        error_message: "#{e.class}: #{e.message}",
        finished_at: Time.current
      )
      Rails.logger.error("[Scraper] #{agency.name} #{job_type} failed: #{e.message}")
      log
    end
  end
end
