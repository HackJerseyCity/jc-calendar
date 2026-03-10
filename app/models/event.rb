class Event < ApplicationRecord
  has_paper_trail

  belongs_to :agency

  validates :title, presence: true
  validates :starts_at, presence: true
  validates :source_uid, uniqueness: { scope: :agency_id }, allow_nil: true

  scope :upcoming, -> { where("starts_at >= ?", Time.current).order(:starts_at) }
  scope :past, -> { where("starts_at < ?", Time.current).order(starts_at: :desc) }
  scope :this_month, -> {
    where(starts_at: Time.current.beginning_of_month..Time.current.end_of_month)
  }
end
