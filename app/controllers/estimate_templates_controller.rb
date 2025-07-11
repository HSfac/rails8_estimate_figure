class EstimateTemplatesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_template, only: [:show, :use_template, :generate_from_template]
  before_action :set_or_create_project, only: [:use_template, :generate_from_template]
  
  def index
    @templates = EstimateTemplate.active
    @categories = EstimateTemplate.categories.keys.map do |key|
      [EstimateTemplate.new(category: key).category_name, key]
    end
    
    if params[:category].present?
      @templates = @templates.by_category(params[:category])
    end
  end
  
  def show
    @template = EstimateTemplate.find(params[:id])
  end
  
  def use_template
    # 템플릿 사용 폼을 보여주는 페이지
  end
  
  def generate_from_template
    # 템플릿 데이터와 사용자 입력을 기반으로 견적 생성
    template_data = @template.template_data
    user_inputs = params[:template_inputs] || {}
    
    # AI 프롬프트 생성
    prompt = build_template_prompt(@template, user_inputs)
    
    # 프로젝트에 메시지 추가
    user_message = @project.messages.create!(
      content: "#{@template.name} 템플릿을 사용한 견적 요청",
      role: 'user'
    )
    
    # AI 응답 생성
    GenerateTemplateEstimateJob.perform_later(@project, @template, user_inputs, prompt)
    
    redirect_to chat_path(project_id: @project.id), notice: '템플릿 기반 견적을 생성하고 있습니다!'
  end
  
  private
  
  def set_template
    @template = EstimateTemplate.find(params[:id])
  end
  
  def set_or_create_project
    if params[:project_id].present?
      @project = current_user.projects.find(params[:project_id])
    else
      @project = current_user.projects.create!(
        title: "#{@template.name} 견적 요청 #{Time.current.strftime('%Y-%m-%d %H:%M')}"
      )
      session[:current_project_id] = @project.id
    end
  end
  
  def build_template_prompt(template, user_inputs)
    prompt = <<~PROMPT
      #{template.name} 템플릿을 사용한 견적 요청입니다.
      
      템플릿 정보:
      - 카테고리: #{template.category_name}
      - 설명: #{template.description}
      
      사용자 입력:
    PROMPT
    
    user_inputs.each do |key, value|
      if value.is_a?(Array)
        prompt += "- #{key}: #{value.join(', ')}\n"
      else
        prompt += "- #{key}: #{value}\n"
      end
    end
    
    prompt += <<~PROMPT
      
      위 정보를 바탕으로 상세한 견적서를 작성해주세요. 
      다음 항목들을 포함해주세요:
      1. 프로젝트 개요
      2. 필요한 기능들과 예상 개발 시간
      3. 총 견적 금액
      4. 개발 일정
      5. 추가 권장사항
    PROMPT
    
    prompt
  end
end
