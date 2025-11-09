class ClickEvent < ApplicationRecord
  belongs_to :short_url

  validates :clicked_at, presence: true

  before_validation :set_clicked_at, on: :create

  scope :between, lambda { |start_time, end_time|
    query = all
    query = query.where(arel_table[:clicked_at].gteq(start_time)) if start_time.present?
    query = query.where(arel_table[:clicked_at].lteq(end_time)) if end_time.present?
    query
  }

  private

  def set_clicked_at
    self.clicked_at ||= Time.current
  end
end
