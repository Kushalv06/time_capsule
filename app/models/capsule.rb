class Capsule < ApplicationRecord
  validates :title, :body, :unlock_on, presence: true

  scope :locked, -> { where("unlock_on > ?", Date.today) }
  scope :unlocked, -> { where("unlock_on <= ?", Date.today) }

  def locked?
    unlock_on.present? && unlock_on > Date.today
  end

  def unlocked?
    unlock_on.present? && unlock_on <= Date.today
  end

  def days_until_unlock
    return 0 if unlock_on.nil? || unlocked?

    (unlock_on - Date.today).to_i
  end
end
