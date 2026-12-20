class Capsule < ApplicationRecord
  validates :title, :body, :unlock_on, presence: true

  def locked?
    unlock_on.present? && unlock_on > Date.today
  end

  def unlocked?
    unlock_on.present? && unlock_on <= Date.today
  end
end
