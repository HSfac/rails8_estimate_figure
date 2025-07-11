class EstimateBuilder
  include ActiveModel::Model
  
  HOURLY_RATE = 80.0 # $80 per hour
  BUFFER_PERCENTAGE = 0.10 # 10% buffer
  
  # 모듈별 예상 시간 (시간 단위)
  MODULE_HOURS = {
    "login" => 8,
    "authentication" => 8,
    "user_registration" => 6,
    "file_upload" => 12,
    "image_upload" => 10,
    "dashboard" => 16,
    "admin_panel" => 20,
    "api" => 24,
    "database" => 8,
    "crud" => 12,
    "search" => 16,
    "notification" => 14,
    "email" => 10,
    "payment" => 24,
    "chat" => 32,
    "real_time" => 20,
    "mobile_responsive" => 12,
    "ui_ux" => 16,
    "testing" => 8,
    "deployment" => 6,
    "unparsed" => 20 # 파싱되지 않은 요구사항에 대한 기본값
  }.freeze
  
  def self.call(project)
    new(project: project).build_estimate
  end
  
  attr_accessor :project
  
  def build_estimate
    return unless project.present?
    
    total_hours = calculate_total_hours
    subtotal_cents = (total_hours * HOURLY_RATE * 100).round
    buffer_cents = (subtotal_cents * BUFFER_PERCENTAGE).round
    total_cents = subtotal_cents + buffer_cents
    
    # 기존 견적 업데이트 또는 새로 생성
    estimate = project.estimates.first_or_initialize
    estimate.update!(
      subtotal_cents: subtotal_cents,
      total_cents: total_cents,
      currency: "USD"
    )
    
    estimate
  end
  
  private
  
  def calculate_total_hours
    total_hours = 0
    unique_modules = Set.new
    
    project.requirements.each do |requirement|
      if requirement.gpt_modules.present? && requirement.gpt_modules.is_a?(Hash)
        modules = requirement.gpt_modules["modules"] || []
        modules.each do |module_name|
          unique_modules.add(module_name.downcase)
        end
        
        # 복잡도에 따른 승수 적용
        complexity_multiplier = case requirement.gpt_modules["complexity"]
                              when "simple" then 0.8
                              when "complex" then 1.5
                              else 1.0 # medium
                              end
        
        # 각 모듈의 시간에 복잡도 승수 적용
        modules.each do |module_name|
          base_hours = MODULE_HOURS[module_name.downcase] || MODULE_HOURS["unparsed"]
          total_hours += base_hours * complexity_multiplier
        end
      else
        # GPT 분석 결과가 없는 경우 기본값 사용
        total_hours += MODULE_HOURS["unparsed"]
      end
    end
    
    # 최소 시간 보장
    [total_hours, 8].max
  end
end 