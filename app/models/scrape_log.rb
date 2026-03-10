class ScrapeLog < ApplicationRecord
  belongs_to :agency

  scope :recent, -> { order(started_at: :desc) }

  def duration
    return nil unless started_at && finished_at
    finished_at - started_at
  end

  def success?
    status == "success"
  end
end
