class Requirement < ApplicationRecord
  belongs_to :project
  
  has_one_attached :image
  
  validates :description, presence: true
  
  validate :image_format_and_size
  
  private
  
  def image_format_and_size
    return unless image.attached?
    
    unless image.content_type.in?(%w[image/jpeg image/jpg image/png image/gif image/webp])
      errors.add(:image, "must be a valid image format")
    end
    
    if image.byte_size > 10.megabytes
      errors.add(:image, "should be less than 10MB")
    end
  end
end
