require "net/http"
require "json"

module Scrapers
  class HpcScraper < BaseScraper
    CALENDAR_DATASET_URL = "https://data.jerseycitynj.gov/api/explore/v2.1/catalog/datasets/historic-preservation-commission-2026-meeting-dates".freeze
    AGENDAS_API_URL = "https://data.jerseycitynj.gov/api/explore/v2.1/catalog/datasets/hpc-agendas-2026".freeze

    MEETING_LOCATION = "1st Floor Board Room, Holloway Building, 4 Jackson Square, Jersey City NJ 07305".freeze
    MEETING_TIME_HOUR = 18
    MEETING_TIME_MIN = 30

    # 2026 meeting dates from the official HPC calendar PDF
    MEETING_DATES_2026 = [
      Date.new(2026, 1, 12),
      Date.new(2026, 2, 9),
      Date.new(2026, 3, 9),
      Date.new(2026, 4, 13),
      Date.new(2026, 5, 11),
      Date.new(2026, 6, 15),
      Date.new(2026, 7, 13),
      Date.new(2026, 8, 17),
      Date.new(2026, 9, 14),
      Date.new(2026, 10, 19),
      Date.new(2026, 11, 16),
      Date.new(2026, 12, 14)
    ].freeze

    private

    def fetch_events
      created = 0
      updated = 0

      MEETING_DATES_2026.each do |date|
        source_uid = "hpc-meeting-#{date.iso8601}"
        starts_at = Time.use_zone("Eastern Time (US & Canada)") do
          Time.zone.local(date.year, date.month, date.day, MEETING_TIME_HOUR, MEETING_TIME_MIN)
        end

        event = agency.events.find_or_initialize_by(source_uid: source_uid)
        is_new = event.new_record?

        event.assign_attributes(
          title: "Historic Preservation Commission Regular Meeting",
          starts_at: starts_at,
          location: MEETING_LOCATION,
          source_url: "https://data.jerseycitynj.gov/explore/dataset/historic-preservation-commission-2026-meeting-dates/information/"
        )

        if event.changed?
          event.save!
          is_new ? created += 1 : updated += 1
        end
      end

      { found: MEETING_DATES_2026.size, created: created, updated: updated }
    end

    def fetch_documents
      data = fetch_json(AGENDAS_API_URL)
      attachments = data.dig("dataset", "attachments") || data["attachments"] || []
      pdfs = attachments.select { |a| a["mimetype"] == "application/pdf" }

      created = 0
      updated = 0

      pdfs.each do |attachment|
        title = attachment["title"]&.gsub(/\.pdf$/i, "")&.strip
        next if title.blank?

        document_url = attachment["url"]
        published_on = extract_meeting_date_from_title(title)

        item = agency.agenda_items.find_or_initialize_by(
          title: title,
          published_on: published_on
        )
        is_new = item.new_record?

        item.assign_attributes(
          document_url: document_url,
          category: "agenda"
        )

        if item.changed?
          item.save!
          is_new ? created += 1 : updated += 1
        end
      end

      { found: pdfs.size, created: created, updated: updated }
    end

    # Parse dates from titles like "1-12-26 Agenda Regular HPC Meeting"
    def extract_meeting_date_from_title(title)
      return nil if title.blank?

      if title.match?(/\A(\d{1,2})-(\d{1,2})-(\d{2,4})\b/)
        match = title.match(/\A(\d{1,2})-(\d{1,2})-(\d{2,4})\b/)
        month = match[1].to_i
        day = match[2].to_i
        year = match[3].to_i
        year += 2000 if year < 100
        Date.new(year, month, day)
      end
    rescue Date::Error
      nil
    end
  end
end
