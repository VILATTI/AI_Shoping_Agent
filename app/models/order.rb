class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy

  validates :status, inclusion: { in: %w[pending confirmed payment_failed] }
  validates :total, numericality: { greater_than: 0 }
end
