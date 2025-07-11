class EnhancedEstimateBuilder < EstimateBuilder
  
  # 지역별 시급 (USD)
  REGIONAL_RATES = {
    'korea' => 35.0,
    'eastern_europe' => 25.0,
    'india' => 15.0,
    'us_west' => 120.0,
    'us_east' => 100.0,
    'western_europe' => 90.0
  }.freeze
  
  # 품질 등급별 승수
  QUALITY_MULTIPLIERS = {
    'startup_mvp' => 0.7,      # MVP 수준
    'standard' => 1.0,         # 일반적인 품질
    'enterprise' => 1.5,       # 엔터프라이즈급
    'premium' => 2.0           # 프리미엄 품질
  }.freeze
  
  def self.call(project, options = {})
    new(project: project, options: options).build_detailed_estimate
  end
  
  attr_accessor :project, :options
  
  def initialize(project:, options: {})
    @project = project
    @options = {
      region: 'korea',
      quality: 'standard',
      urgency: 'normal',
      include_maintenance: true,
      include_hosting: true
    }.merge(options)
  end
  
  def build_detailed_estimate
    analysis = ProjectAnalyzer.call(project)
    
    line_items = calculate_detailed_line_items(analysis)
    additional_costs = calculate_additional_costs(analysis)
    
    total_development_cost = line_items.sum { |item| item[:total_cost] }
    total_additional_cost = additional_costs.sum { |item| item[:cost] }
    
    subtotal = total_development_cost + total_additional_cost
    tax_amount = subtotal * 0.1 # 10% 부가세
    total = subtotal + tax_amount
    
    {
      project_analysis: analysis,
      line_items: line_items,
      additional_costs: additional_costs,
      cost_breakdown: {
        subtotal: subtotal,
        tax: tax_amount,
        total: total,
        currency: 'USD'
      },
      payment_schedule: generate_payment_schedule(total),
      timeline: analysis[:timeline_estimate],
      team: analysis[:team_recommendation],
      assumptions: generate_assumptions,
      risks: analysis[:risk_factors],
      technology_stack: analysis[:technology_stack]
    }
  end
  
  private
  
  def calculate_detailed_line_items(analysis)
    modules = extract_modules_from_analysis(analysis)
    hourly_rate = REGIONAL_RATES[@options[:region]]
    quality_multiplier = QUALITY_MULTIPLIERS[@options[:quality]]
    urgency_multiplier = @options[:urgency] == 'urgent' ? 1.3 : 1.0
    
    line_items = []
    
    modules.each do |module_name|
      base_hours = MODULE_HOURS[module_name] || MODULE_HOURS["unparsed"]
      
      # 복잡도 조정
      complexity_multiplier = case analysis[:complexity_score]
                              when 'simple' then 0.8
                              when 'medium' then 1.0
                              when 'complex' then 1.3
                              when 'enterprise' then 1.6
                              end
      
      adjusted_hours = (base_hours * complexity_multiplier * quality_multiplier * urgency_multiplier).round(1)
      cost_per_hour = hourly_rate
      total_cost = adjusted_hours * cost_per_hour
      
      line_items << {
        module: module_name,
        description: get_module_description(module_name),
        hours: adjusted_hours,
        rate_per_hour: cost_per_hour,
        total_cost: total_cost,
        complexity: analysis[:complexity_score]
      }
    end
    
    line_items
  end
  
  def calculate_additional_costs(analysis)
    additional_costs = []
    
    # 호스팅 비용
    if @options[:include_hosting]
      hosting_cost = case analysis[:complexity_score]
                     when 'simple' then 50
                     when 'medium' then 150
                     when 'complex' then 300
                     when 'enterprise' then 500
                     end
      
      additional_costs << {
        category: 'hosting',
        description: '월 호스팅 비용 (첫 6개월)',
        cost: hosting_cost * 6,
        recurring: true,
        monthly_cost: hosting_cost
      }
    end
    
    # 유지보수 비용
    if @options[:include_maintenance]
      development_cost = calculate_total_development_cost(analysis)
      maintenance_cost = development_cost * 0.15 # 개발비의 15%
      
      additional_costs << {
        category: 'maintenance',
        description: '연간 유지보수 비용',
        cost: maintenance_cost,
        recurring: true,
        yearly_cost: maintenance_cost
      }
    end
    
    # 라이센스 비용
    modules = extract_modules_from_analysis(analysis)
    if modules.include?('payment')
      additional_costs << {
        category: 'license',
        description: '결제 처리 수수료 (연간 예상)',
        cost: 2000,
        recurring: true,
        yearly_cost: 2000
      }
    end
    
    if modules.include?('email')
      additional_costs << {
        category: 'license',
        description: '이메일 서비스 (SendGrid/Mailgun)',
        cost: 300,
        recurring: true,
        yearly_cost: 300
      }
    end
    
    additional_costs
  end
  
  def generate_payment_schedule(total_amount)
    schedule = []
    
    case @options[:quality]
    when 'startup_mvp'
      # MVP는 간단한 2단계 결제
      schedule << { phase: '계약금', percentage: 50, amount: total_amount * 0.5 }
      schedule << { phase: '완료 후', percentage: 50, amount: total_amount * 0.5 }
    else
      # 일반적인 3-4단계 결제
      schedule << { phase: '계약금', percentage: 30, amount: total_amount * 0.3 }
      schedule << { phase: '중간금 (50% 완료)', percentage: 30, amount: total_amount * 0.3 }
      schedule << { phase: '중간금 (80% 완료)', percentage: 25, amount: total_amount * 0.25 }
      schedule << { phase: '잔금 (완료 후)', percentage: 15, amount: total_amount * 0.15 }
    end
    
    schedule
  end
  
  def generate_assumptions
    [
      "제공된 요구사항이 정확하고 완전한 것으로 가정",
      "클라이언트가 필요한 자료와 콘텐츠를 적시에 제공한다고 가정",
      "외부 API나 서비스의 정상적인 가용성을 가정",
      "요구사항의 주요 변경은 별도 견적이 필요할 수 있음",
      "테스트는 기능 테스트 중심이며, 성능 테스트는 별도 논의",
      "배포 후 1개월간 무료 버그 수정 지원 포함"
    ]
  end
  
  def get_module_description(module_name)
    descriptions = {
      'login' => '로그인/로그아웃 시스템',
      'authentication' => '사용자 인증 시스템',
      'user_registration' => '회원가입 및 프로필 관리',
      'file_upload' => '파일 업로드 및 관리',
      'image_upload' => '이미지 업로드 및 처리',
      'dashboard' => '관리자/사용자 대시보드',
      'admin_panel' => '관리자 패널',
      'api' => 'REST API 개발',
      'database' => '데이터베이스 설계 및 구축',
      'crud' => '기본 CRUD 작업',
      'search' => '검색 기능',
      'notification' => '알림 시스템',
      'email' => '이메일 기능',
      'payment' => '결제 시스템',
      'chat' => '채팅 시스템',
      'real_time' => '실시간 기능',
      'mobile_responsive' => '모바일 반응형 디자인',
      'ui_ux' => 'UI/UX 디자인',
      'testing' => '테스팅 및 QA',
      'deployment' => '배포 및 설정'
    }
    
    descriptions[module_name] || '기타 개발 작업'
  end
  
  def extract_modules_from_analysis(analysis)
    # ProjectAnalyzer에서 추출된 모듈 사용
    modules = Set.new
    
    project.messages.assistant.each do |message|
      content = message.content
      json_match = content.match(/\{.*"modules".*\}/m)
      
      if json_match
        begin
          parsed = JSON.parse(json_match[0])
          if parsed["modules"].is_a?(Array)
            modules.merge(parsed["modules"].map(&:downcase))
          end
        rescue JSON::ParserError
          # 파싱 실패 시 무시
        end
      end
    end
    
    modules.any? ? modules.to_a : ['unparsed']
  end
  
  def calculate_total_development_cost(analysis)
    line_items = calculate_detailed_line_items(analysis)
    line_items.sum { |item| item[:total_cost] }
  end
end 