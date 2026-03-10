class AgendaItem < ApplicationRecord
  has_paper_trail

  belongs_to :agency

  validates :title, presence: true

  scope :recent, -> { order(published_on: :desc) }
end
