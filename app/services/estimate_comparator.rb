class EstimateComparator
  include ActiveModel::Model
  
  def self.call(project, options = {})
    new(project: project, options: options).compare_estimates
  end
  
  attr_accessor :project, :options
  
  def initialize(project:, options: {})
    @project = project
    @options = options
  end
  
  def compare_estimates
    estimates = generate_multiple_estimates
    
    {
      estimates: estimates,
      comparison: compare_options(estimates),
      recommendations: generate_recommendations(estimates),
      cost_breakdown_chart: generate_cost_breakdown_data(estimates),
      timeline_comparison: generate_timeline_comparison(estimates)
    }
  end
  
  private
  
  def generate_multiple_estimates
    estimates = {}
    
    # 1. MVP 버전 (최소 기능)
    estimates[:mvp] = EnhancedEstimateBuilder.call(project, {
      region: 'korea',
      quality: 'startup_mvp',
      urgency: 'normal',
      include_maintenance: false,
      include_hosting: true
    })
    
    # 2. 표준 버전
    estimates[:standard] = EnhancedEstimateBuilder.call(project, {
      region: 'korea',
      quality: 'standard',
      urgency: 'normal',
      include_maintenance: true,
      include_hosting: true
    })
    
    # 3. 프리미엄 버전
    estimates[:premium] = EnhancedEstimateBuilder.call(project, {
      region: 'korea',
      quality: 'premium',
      urgency: 'normal',
      include_maintenance: true,
      include_hosting: true
    })
    
    # 4. 해외 개발팀 버전 (저가형)
    estimates[:offshore] = EnhancedEstimateBuilder.call(project, {
      region: 'india',
      quality: 'standard',
      urgency: 'normal',
      include_maintenance: true,
      include_hosting: true
    })
    
    estimates
  end
  
  def compare_options(estimates)
    comparison = {}
    
    # 비용 비교
    comparison[:cost] = {
      cheapest: estimates.min_by { |_, est| est[:cost_breakdown][:total] },
      most_expensive: estimates.max_by { |_, est| est[:cost_breakdown][:total] },
      average: estimates.values.sum { |est| est[:cost_breakdown][:total] } / estimates.size
    }
    
    # 개발 기간 비교
    comparison[:timeline] = {
      fastest: estimates.min_by { |_, est| est[:timeline][:total] },
      slowest: estimates.max_by { |_, est| est[:timeline][:total] },
      average: estimates.values.sum { |est| est[:timeline][:total] } / estimates.size
    }
    
    # 위험도 비교
    comparison[:risk] = {
      lowest_risk: estimates.min_by { |_, est| est[:risks].size },
      highest_risk: estimates.max_by { |_, est| est[:risks].size }
    }
    
    comparison
  end
  
  def generate_recommendations(estimates)
    recommendations = []
    
    # 예산 기반 추천
    recommendations << {
      category: 'budget',
      title: '예산 최적화',
      description: 'MVP 버전으로 시작하여 단계적으로 기능을 추가하는 것을 추천합니다.',
      best_option: :mvp,
      reasoning: '초기 투자 비용을 최소화하고 시장 검증 후 확장 가능'
    }
    
    # 품질 기반 추천
    recommendations << {
      category: 'quality',
      title: '품질 최적화',
      description: '표준 품질로 안정적인 개발을 진행하는 것을 추천합니다.',
      best_option: :standard,
      reasoning: '비용 대비 품질이 가장 균형잡힌 선택'
    }
    
    # 시간 기반 추천
    recommendations << {
      category: 'timeline',
      title: '출시 시간 최적화',
      description: '해외 개발팀을 활용하여 비용을 절감하되 품질 관리에 주의가 필요합니다.',
      best_option: :offshore,
      reasoning: '시간대 차이를 활용한 24시간 개발 가능'
    }
    
    recommendations
  end
  
  def generate_cost_breakdown_data(estimates)
    data = {}
    
    estimates.each do |option, estimate|
      data[option] = {
        development: estimate[:line_items].sum { |item| item[:total_cost] },
        hosting: estimate[:additional_costs].select { |cost| cost[:category] == 'hosting' }.sum { |cost| cost[:cost] },
        maintenance: estimate[:additional_costs].select { |cost| cost[:category] == 'maintenance' }.sum { |cost| cost[:cost] },
        licenses: estimate[:additional_costs].select { |cost| cost[:category] == 'license' }.sum { |cost| cost[:cost] },
        tax: estimate[:cost_breakdown][:tax],
        total: estimate[:cost_breakdown][:total]
      }
    end
    
    data
  end
  
  def generate_timeline_comparison(estimates)
    timeline_data = {}
    
    estimates.each do |option, estimate|
      timeline_data[option] = {
        development_weeks: estimate[:timeline][:development].max,
        testing_weeks: estimate[:timeline][:testing],
        deployment_weeks: estimate[:timeline][:deployment].max,
        total_weeks: estimate[:timeline][:total],
        team_size: estimate[:team][:developers].max + 
                  estimate[:team][:designer] + 
                  estimate[:team][:pm].to_i +
                  estimate[:team][:devops].to_i
      }
    end
    
    timeline_data
  end
end 