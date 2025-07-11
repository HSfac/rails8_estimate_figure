class ChatController < ApplicationController
  before_action :authenticate_user!, except: [:show]
  before_action :set_or_create_project, if: :user_signed_in?

  def show
    if user_signed_in?
      @messages = @project.messages.conversation_order
      @message = @project.messages.build
    else
      @messages = []
      @message = Message.new
    end
  end

  def create
    unless user_signed_in?
      redirect_to new_user_session_path, alert: '메시지를 보내려면 로그인이 필요합니다.'
      return
    end
    
    @message = @project.messages.build(message_params)
    @message.role = 'user'
    
    if @message.save
      # 사용자 메시지를 Turbo Stream으로 즉시 추가
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("messages", partial: "message", locals: { message: @message }),
            turbo_stream.append("messages", partial: "loading_message"),
            turbo_stream.replace("message_form", partial: "message_form", locals: { message: @project.messages.build })
          ]
        end
        format.html { redirect_to chat_path }
      end
      
      # 백그라운드에서 GPT 응답 생성 (선택된 모델 사용)
      selected_model = @message.ai_model || 'gpt-4o'
      GenerateGptResponseJob.perform_later(@project, @message.content, selected_model)
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("message_form", partial: "message_form", locals: { message: @message })
        end
        format.html do
          @messages = @project.messages.conversation_order
          render :show
        end
      end
    end
  end

  def new_chat
    # 새 프로젝트 생성
    @project = current_user.projects.create!(
      title: "새 견적 요청 #{Time.current.strftime('%Y-%m-%d %H:%M')}"
    )
    session[:current_project_id] = @project.id
    
    redirect_to chat_path
  end

  private

  def set_or_create_project
    # URL 파라미터에서 프로젝트 ID 확인
    requested_project_id = params[:project_id]
    
    if requested_project_id.present?
      @project = current_user.projects.find_by(id: requested_project_id)
      if @project
        session[:current_project_id] = @project.id
        return
      end
    end
    
    # 세션에서 현재 프로젝트 ID 확인
    project_id = session[:current_project_id]
    
    if project_id.present?
      @project = current_user.projects.find_by(id: project_id)
    end
    
    # 프로젝트가 없으면 새로 생성
    if @project.nil?
      @project = current_user.projects.create!(
        title: "견적 요청 #{Time.current.strftime('%Y-%m-%d %H:%M')}"
      )
      session[:current_project_id] = @project.id
    end
  end

  def message_params
    params.require(:message).permit(:content, :ai_model, attachments: [])
  end
end
