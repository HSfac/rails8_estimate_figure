class ProjectAnalyzer
  include ActiveModel::Model
  
  def self.call(project)
    new(project: project).analyze
  end
  
  attr_accessor :project
  
  def analyze
    {
      complexity_score: calculate_complexity_score,
      risk_factors: identify_risk_factors,
      technology_stack: suggest_technology_stack,
      timeline_estimate: estimate_timeline,
      team_recommendation: recommend_team_size,
      phase_breakdown: create_phase_breakdown
    }
  end
  
  private
  
  def calculate_complexity_score
    score = 0
    
    # 모듈 개수에 따른 복잡도
    unique_modules = extract_unique_modules
    score += unique_modules.size * 2
    
    # 특정 복잡한 모듈들에 대한 가중치
    complex_modules = %w[payment real_time chat api admin_panel]
    complex_count = (unique_modules & complex_modules).size
    score += complex_count * 5
    
    # 메시지 길이와 상세도
    avg_message_length = project.messages.user.average(:content).to_f
    score += (avg_message_length / 100).round
    
    case score
    when 0..15 then 'simple'
    when 16..35 then 'medium'
    when 36..60 then 'complex'
    else 'enterprise'
    end
  end
  
  def identify_risk_factors
    risks = []
    modules = extract_unique_modules
    
    risks << "결제 보안 및 PCI 컴플라이언스" if modules.include?('payment')
    risks << "실시간 성능 최적화" if modules.include?('real_time')
    risks << "확장성 및 서버 부하" if modules.include?('chat')
    risks << "API 보안 및 레이트 리미팅" if modules.include?('api')
    risks << "데이터 백업 및 복구" if modules.include?('database')
    risks << "사용자 데이터 프라이버시" if modules.include?('user_registration')
    
    risks
  end
  
  def suggest_technology_stack
    modules = extract_unique_modules
    stack = {
      backend: [],
      frontend: [],
      database: [],
      infrastructure: [],
      third_party: []
    }
    
    # 백엔드
    stack[:backend] << "Ruby on Rails" # 기본
    stack[:backend] << "Redis" if modules.include?('chat') || modules.include?('real_time')
    stack[:backend] << "Sidekiq" if modules.any? { |m| %w[email notification].include?(m) }
    
    # 프론트엔드
    stack[:frontend] << "React/Vue.js" if modules.include?('dashboard')
    stack[:frontend] << "WebSocket" if modules.include?('real_time')
    stack[:frontend] << "PWA" if modules.include?('mobile_responsive')
    
    # 데이터베이스
    stack[:database] << "PostgreSQL"
    stack[:database] << "ElasticSearch" if modules.include?('search')
    
    # 인프라
    stack[:infrastructure] << "Docker"
    stack[:infrastructure] << "AWS/GCP" if calculate_complexity_score != 'simple'
    stack[:infrastructure] << "CDN" if modules.include?('file_upload')
    
    # 써드파티
    stack[:third_party] << "Stripe/PayPal" if modules.include?('payment')
    stack[:third_party] << "SendGrid/Mailgun" if modules.include?('email')
    stack[:third_party] << "Firebase" if modules.include?('notification')
    
    stack
  end
  
  def estimate_timeline
    complexity = calculate_complexity_score
    base_weeks = case complexity
                 when 'simple' then 4..8
                 when 'medium' then 8..16
                 when 'complex' then 16..24
                 else 24..40
                 end
    
    {
      development: base_weeks,
      testing: (base_weeks.max * 0.3).round,
      deployment: 1..2,
      total: (base_weeks.max * 1.5).round
    }
  end
  
  def recommend_team_size
    complexity = calculate_complexity_score
    modules = extract_unique_modules
    
    case complexity
    when 'simple'
      { developers: 1..2, designer: 1, pm: 0 }
    when 'medium'
      { developers: 2..3, designer: 1, pm: 0.5 }
    when 'complex'
      { developers: 3..5, designer: 1..2, pm: 1, devops: 1 }
    else
      { developers: 5..8, designer: 2, pm: 1, devops: 1..2, qa: 1..2 }
    end
  end
  
  def create_phase_breakdown
    modules = extract_unique_modules
    
    phases = {}
    
    # Phase 1: 기초 설정
    phases[:phase1] = {
      name: "프로젝트 설정 및 기초 인프라",
      duration_weeks: 1..2,
      tasks: ["프로젝트 초기화", "데이터베이스 설계", "기본 인증 시스템"],
      modules: modules & %w[authentication user_registration database]
    }
    
    # Phase 2: 핵심 기능
    core_modules = modules & %w[dashboard crud api]
    if core_modules.any?
      phases[:phase2] = {
        name: "핵심 기능 개발",
        duration_weeks: 3..6,
        tasks: ["기본 CRUD", "대시보드", "API 개발"],
        modules: core_modules
      }
    end
    
    # Phase 3: 고급 기능
    advanced_modules = modules & %w[payment chat real_time notification search]
    if advanced_modules.any?
      phases[:phase3] = {
        name: "고급 기능 및 통합",
        duration_weeks: 4..8,
        tasks: ["결제 시스템", "실시간 기능", "외부 서비스 연동"],
        modules: advanced_modules
      }
    end
    
    # Phase 4: 마무리
    phases[:phase4] = {
      name: "테스팅 및 배포",
      duration_weeks: 2..4,
      tasks: ["통합 테스트", "성능 최적화", "배포 및 모니터링"],
      modules: %w[testing deployment]
    }
    
    phases
  end
  
  def extract_unique_modules
    modules = Set.new
    
    project.messages.assistant.each do |message|
      # JSON 형태의 모듈 정보 추출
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
    
    modules.to_a
  end
end 