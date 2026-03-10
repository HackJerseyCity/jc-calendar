class Agency < ApplicationRecord
  has_paper_trail

  has_many :events, dependent: :destroy
  has_many :agenda_items, dependent: :destroy
  has_many :scrape_logs, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  scope :enabled, -> { where(scrape_enabled: true) }

  before_validation :generate_slug, on: :create

  def to_param
    slug
  end

  SCRAPER_REGISTRY = {
    "jersey-city-redevelopment-agency" => "Scrapers::JcraScraper",
    "jc-planning-board" => "Scrapers::JcPlanningBoardScraper",
    "historic-preservation-commission" => "Scrapers::HpcScraper"
  }.freeze

  def scraper_class
    class_name = SCRAPER_REGISTRY[slug]
    class_name&.constantize
  rescue NameError
    nil
  end

  def upcoming_events
    events.where("starts_at >= ?", Time.current).order(:starts_at)
  end

  def recent_agendas(limit = 10)
    agenda_items.order(published_on: :desc).limit(limit)
  end

  private

  def generate_slug
    self.slug ||= name&.parameterize
  end
end
