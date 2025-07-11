class EstimateTemplate < ApplicationRecord
  validates :name, presence: true
  validates :description, presence: true
  validates :category, presence: true
  validates :template_data, presence: true
  
  scope :active, -> { where(is_active: true) }
  scope :by_category, ->(category) { where(category: category) }
  
  enum :category, {
    web_app: 'web_app',
    mobile_app: 'mobile_app', 
    enterprise: 'enterprise',
    ecommerce: 'ecommerce',
    social: 'social',
    utility: 'utility'
  }
  
  # 템플릿 데이터 구조 예시:
  # {
  #   "fields": [
  #     {
  #       "name": "project_type",
  #       "label": "프로젝트 유형",
  #       "type": "select",
  #       "options": ["쇼핑몰", "블로그", "포트폴리오"],
  #       "required": true
  #     },
  #     {
  #       "name": "features",
  #       "label": "필요한 기능",
  #       "type": "checkbox",
  #       "options": ["로그인", "결제", "관리자페이지"],
  #       "required": true
  #     }
  #   ],
  #   "base_modules": ["authentication", "responsive_design"],
  #   "estimated_hours": 200
  # }
  
  def category_name
    case category
    when 'web_app'
      '웹 애플리케이션'
    when 'mobile_app'
      '모바일 앱'
    when 'enterprise'
      '엔터프라이즈 솔루션'
    when 'ecommerce'
      'E-커머스'
    when 'social'
      'SNS/소셜'
    when 'utility'
      '유틸리티/도구'
    else
      category.humanize
    end
  end
  
  def estimated_price
    base_hours = template_data.dig('estimated_hours') || 100
    hourly_rate = 50000 # 시간당 5만원
    base_hours * hourly_rate
  end
end
