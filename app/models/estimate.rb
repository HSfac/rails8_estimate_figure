class Estimate < ApplicationRecord
  belongs_to :project
  
  validates :subtotal_cents, :total_cents, presence: true, numericality: { greater_than: 0 }
  validates :currency, presence: true, inclusion: { in: %w[USD] }
  
  # Money methods
  def subtotal_dollars
    subtotal_cents / 100.0
  end
  
  def total_dollars
    total_cents / 100.0
  end
  
  def formatted_subtotal
    "$#{sprintf('%.2f', subtotal_dollars)}"
  end
  
  def formatted_total
    "$#{sprintf('%.2f', total_dollars)}"
  end
end
