require "net/http"
require "json"

module Scrapers
  class JcPlanningBoardScraper < BaseScraper
    CALENDAR_API_URL = "https://www.jerseycitynj.gov/Common/controls/WorkspaceCalendar/ws/WorkspaceCalendarWS.asmx/Modern_Events".freeze
    AGENDAS_API_URL = "https://data.jerseycitynj.gov/api/explore/v2.1/catalog/datasets/planning-board-agendas-2026".freeze

    # WorkspaceCalendar constants
    PORTLET_INSTANCE_ID = "215794".freeze
    PRIMARY_CALENDAR_ID = "12409811".freeze
    PLANNING_BOARD_FILTER = /planning board meeting/i

    private

    def fetch_events
      events_data = fetch_calendar_events
      planning_events = events_data.select { |e| e["name"]&.match?(PLANNING_BOARD_FILTER) }

      created = 0
      updated = 0

      planning_events.each do |event_data|
        source_uid = "jc-workspace-calendar-#{event_data['eventID']}"
        starts_at = parse_local_datetime(event_data["localStartDate"])
        ends_at = parse_local_datetime(event_data["localEndDate"])
        next unless starts_at

        event = agency.events.find_or_initialize_by(source_uid: source_uid)
        is_new = event.new_record?

        event.assign_attributes(
          title: clean_text(event_data["name"]),
          description: clean_text(event_data["description"]).presence,
          starts_at: starts_at,
          ends_at: ends_at,
          location: clean_text(event_data["location"]).presence,
          source_url: "https://www.jerseycitynj.gov/cms/One.aspx?portalId=6189744&pageId=6189760"
        )

        if event.changed?
          event.save!
          is_new ? created += 1 : updated += 1
        end
      end

      { found: planning_events.size, created: created, updated: updated }
    end

    def fetch_documents
      data = fetch_json(AGENDAS_API_URL)
      attachments = data.dig("dataset", "attachments") || data["attachments"] || []

      # Filter to PDFs only
      pdfs = attachments.select { |a| a["mimetype"] == "application/pdf" }

      created = 0
      updated = 0

      pdfs.each do |attachment|
        title = attachment["title"]&.gsub(/\.pdf$/i, "")&.strip
        # Strip leading number prefix like "01. " or "05. "
        title = title&.sub(/\A\d+\.\s*/, "")
        next if title.blank?

        document_url = attachment["url"]
        published_on = extract_meeting_date(title) || extract_meeting_date(attachment["id"])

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

    def fetch_calendar_events
      # Fetch full year range
      from_date = Date.new(Date.current.year, 1, 1)
      to_date = Date.new(Date.current.year, 12, 31)

      body = {
        portletInstanceId: PORTLET_INSTANCE_ID,
        primaryCalendarId: PRIMARY_CALENDAR_ID,
        calendarIds: [PRIMARY_CALENDAR_ID],
        localFromDate: "#{from_date.strftime('%Y-%m-%d')}T05:00:00.000Z",
        localToDate: "#{to_date.strftime('%Y-%m-%d')}T04:59:59.999Z",
        filterFieldValue: "",
        searchText: "",
        categoryFieldValue: "",
        filterOptions: []
      }

      headers = {
        "Content-Type" => "application/json; charset=UTF-8",
        "Accept" => "application/json, text/javascript, */*; q=0.01",
        "Origin" => "https://www.jerseycitynj.gov",
        "Referer" => "https://www.jerseycitynj.gov/cms/One.aspx?portalId=6189744&pageId=6189760"
      }

      data = fetch_json(CALENDAR_API_URL, method: :post, body: body, headers: headers)
      data.dig("d", "events") || []
    end

    # Parse "2026-03-10 15:07:00" as Eastern Time
    def parse_local_datetime(str)
      return nil if str.blank?
      Time.use_zone("Eastern Time (US & Canada)") do
        Time.zone.parse(str)
      end
    end

    MONTHS = Date::MONTHNAMES.compact.map(&:downcase).freeze

    # Extract date from titles like "January 13, 2026 Mtg" or "February 24, 2026 Mtg.v3"
    def extract_meeting_date(str)
      return nil if str.blank?
      if str.match?(/\b(#{MONTHS.join("|")})\s+(\d{1,2}),?\s+(\d{4})\b/i)
        match = str.match(/\b(#{MONTHS.join("|")})\s+(\d{1,2}),?\s+(\d{4})\b/i)
        month_idx = MONTHS.index(match[1].downcase) + 1
        Date.new(match[3].to_i, month_idx, match[2].to_i)
      end
    rescue Date::Error
      nil
    end
  end
end
