class RequirementsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project
  before_action :set_requirement, only: [:show]

  def create
    @requirement = @project.requirements.build(requirement_params)
    
    if @requirement.save
      # GPT 분석 수행
      analyze_requirement_async(@requirement)
      
      respond_to do |format|
        format.html { redirect_to [@project, @requirement], notice: 'Requirement was successfully created.' }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to @project, alert: 'Failed to create requirement.' }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("requirement_form", partial: "projects/requirement_form", locals: { project: @project, requirement: @requirement }) }
      end
    end
  end

  def show
  end

  private

  def set_project
    @project = current_user.projects.find(params[:project_id])
  end

  def set_requirement
    @requirement = @project.requirements.find(params[:id])
  end

  def requirement_params
    params.require(:requirement).permit(:description, :image)
  end
  
  def analyze_requirement_async(requirement)
    # 백그라운드에서 GPT 분석 수행 (나중에 Job으로 변경 예정)
    Thread.new do
      Rails.application.executor.wrap do
        begin
          result = RequirementAnalyzer.call(requirement.description)
          requirement.update_column(:gpt_modules, result)
          
          # 분석 완료 후 견적 생성
          EstimateBuilder.call(requirement.project)
        rescue => e
          Rails.logger.error "Requirement analysis failed: #{e.message}"
        end
      end
    end
  end
end
