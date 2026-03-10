require "net/http"
require "json"
require "cgi"

module Scrapers
  class JcraScraper < BaseScraper
    CALENDAR_URL = "https://thejcra.org/calendar/".freeze
    DOCUMENTS_URL = "https://thejcra.org/public-documents/".freeze

    private

    def fetch_events
      doc = fetch_page(agency.calendar_url.presence || CALENDAR_URL)

      # Try JSON-LD first, fall back to HTML parsing
      events_data = extract_json_ld_events(doc)
      if events_data.any?
        import_json_ld_events(events_data)
      else
        import_html_events(doc)
      end
    end

    def import_json_ld_events(events_data)
      created = 0
      updated = 0

      events_data.each do |event_data|
        source_uid = event_data["url"]
        next if source_uid.blank?

        event = agency.events.find_or_initialize_by(source_uid: source_uid)
        is_new = event.new_record?

        event.assign_attributes(
          title: clean_text(event_data["name"]),
          description: event_data["description"].presence,
          starts_at: parse_datetime(event_data["startDate"]),
          ends_at: parse_datetime(event_data["endDate"]),
          location: format_location(event_data["location"]),
          source_url: event_data["url"]
        )

        if event.changed?
          event.save!
          is_new ? created += 1 : updated += 1
        end
      end

      { found: events_data.size, created: created, updated: updated }
    end

    def import_html_events(doc)
      created = 0
      updated = 0

      # The Events Calendar list view uses h3.tribe-common-h3 > a for event links
      event_links = doc.css("h3 a[href*='/event/']")

      event_links.each do |link|
        title = link.text.strip
        source_url = link["href"]
        next if title.blank? || source_url.blank?

        source_url = "https://thejcra.org#{source_url}" unless source_url.start_with?("http")

        # Fetch individual event page for structured data
        begin
          event_doc = fetch_page(source_url)
          event_json = extract_json_ld_events(event_doc).first

          if event_json
            event = agency.events.find_or_initialize_by(source_uid: source_url)
            is_new = event.new_record?

            event.assign_attributes(
              title: event_json["name"] || title,
              description: event_json["description"].presence,
              starts_at: parse_datetime(event_json["startDate"]),
              ends_at: parse_datetime(event_json["endDate"]),
              location: format_location(event_json["location"]),
              source_url: source_url
            )

            if event.changed?
              event.save!
              is_new ? created += 1 : updated += 1
            end
          end
        rescue => e
          Rails.logger.warn("[JcraScraper] Failed to fetch event #{source_url}: #{e.message}")
        end
      end

      { found: event_links.size, created: created, updated: updated }
    end

    def fetch_documents
      doc = fetch_page(agency.documents_url.presence || DOCUMENTS_URL)

      links = doc.css("a[href*='wp-content/uploads']").select { |a|
        a["href"]&.match?(/\.(pdf|doc|docx)$/i)
      }

      created = 0
      updated = 0

      links.each do |link|
        title = link.text.strip
        next if title.blank?

        url = link["href"]
        url = "https://thejcra.org#{url}" unless url.start_with?("http")

        published_on = extract_date_from_title(title) || extract_date_from_url(url)
        category = extract_category(title)

        item = agency.agenda_items.find_or_initialize_by(
          title: title,
          published_on: published_on
        )
        is_new = item.new_record?

        item.assign_attributes(
          document_url: url,
          category: category
        )

        if item.changed?
          item.save!
          is_new ? created += 1 : updated += 1
        end
      end

      { found: links.size, created: created, updated: updated }
    end

    def extract_json_ld_events(doc)
      events = []
      doc.css('script[type="application/ld+json"]').each do |script|
        data = JSON.parse(script.text) rescue nil
        case data
        when Hash
          events << data if data["@type"] == "Event"
          # Handle @graph arrays (Yoast SEO format)
          if data["@graph"].is_a?(Array)
            data["@graph"].each { |item| events << item if item["@type"] == "Event" }
          end
        when Array
          data.each { |item| events << item if item.is_a?(Hash) && item["@type"] == "Event" }
        end
      end
      events
    end

    def parse_datetime(str)
      return nil if str.blank?
      Time.parse(str)
    rescue ArgumentError
      nil
    end

    def format_location(loc)
      return nil unless loc.is_a?(Hash)

      parts = [loc["name"]]
      if (addr = loc["address"]).is_a?(Hash)
        parts << [
          addr["streetAddress"],
          addr["addressLocality"],
          addr["addressRegion"],
          addr["postalCode"]
        ].compact.join(", ")
      end
      parts.compact.join(" - ")
    end

    MONTHS = Date::MONTHNAMES.compact.map(&:downcase).freeze

    def extract_date_from_title(title)
      # Match patterns like "February 2026" or "January 2025"
      if title.match?(/\b(#{MONTHS.join("|")})\s+\d{4}\b/i)
        match = title.match(/\b(#{MONTHS.join("|")})\s+(\d{4})\b/i)
        month_idx = MONTHS.index(match[1].downcase) + 1
        Date.new(match[2].to_i, month_idx, 1)
      end
    end

    def extract_date_from_url(url)
      # Extract from wp-content/uploads/2026/02/filename.pdf
      if url.match?(%r{/uploads/(\d{4})/(\d{2})/})
        match = url.match(%r{/uploads/(\d{4})/(\d{2})/})
        Date.new(match[1].to_i, match[2].to_i, 1)
      end
    end

    def extract_category(title)
      case title.downcase
      when /agenda/ then "agenda"
      when /resolution/ then "resolution"
      when /minute/ then "minutes"
      else "document"
      end
    end
  end
end
