class GenerateGptResponseJob < ApplicationJob
  queue_as :default

  def perform(project, user_message, selected_model = 'gpt-4o')
    # 기존 RequirementAnalyzer 서비스를 사용하여 GPT 응답 생성
    analyzer = RequirementAnalyzer.new
    
    # 대화형 프롬프트로 변경
    prompt = build_conversation_prompt(project, user_message)
    
    begin
      # GPT 응답 생성 (선택된 모델 사용)
      response = analyzer.analyze_for_chat(prompt, selected_model)
      
      # 응답 메시지 생성
      assistant_message = project.messages.create!(
        content: response[:response],
        role: 'assistant'
      )
      
      # 견적이 포함된 경우 견적 생성
      if response[:modules].present?
        estimate = EstimateBuilder.new(project, response[:modules]).build
        
        # 견적 정보를 포함한 추가 메시지 생성
        estimate_message = project.messages.create!(
          content: build_estimate_message(estimate, response[:reasoning]),
          role: 'assistant'
        )
        
        # 두 메시지 모두 스트리밍
        broadcast_message(assistant_message)
        broadcast_message(estimate_message)
      else
        # 일반 응답만 스트리밍
        broadcast_message(assistant_message)
      end
      
    rescue => e
      # 에러 발생 시 로딩 메시지 제거 후 에러 메시지 전송
      Turbo::StreamsChannel.broadcast_remove_to(
        "project_#{project.id}",
        target: "loading-message"
      )
      
      error_message = project.messages.create!(
        content: "죄송합니다. 일시적인 오류가 발생했습니다. 다시 시도해주세요. 😅",
        role: 'assistant'
      )
      
      Turbo::StreamsChannel.broadcast_append_to(
        "project_#{project.id}",
        target: "messages",
        partial: "chat/message",
        locals: { message: error_message }
      )
    end
  end

  private

  def build_conversation_prompt(project, user_message)
    # 간단한 프롬프트로 변경 (대화 히스토리 제거)
    user_message
  end

  def build_estimate_message(estimate, reasoning = "")
    <<~MESSAGE
      📊 **견적서가 생성되었습니다!**
      
      **총 견적 금액: $#{estimate.total_cents / 100}**
      
      **상세 내역:**
      #{estimate.estimate_line_items.map { |item| "• #{item.description}: $#{item.amount_cents / 100}" }.join("\n")}
      
      #{"**분석 근거:**\n#{reasoning}\n" if reasoning.present?}
      
      [PDF 다운로드](/projects/#{estimate.project_id}/estimate.pdf)
    MESSAGE
  end

  def broadcast_message(message)
    # 로딩 메시지 제거 후 실제 메시지 추가
    Turbo::StreamsChannel.broadcast_remove_to(
      "project_#{message.project_id}",
      target: "loading-message"
    )
    
    # 실제 AI 응답 메시지 추가
    Turbo::StreamsChannel.broadcast_append_to(
      "project_#{message.project_id}",
      target: "messages",
      partial: "chat/message",
      locals: { message: message }
    )
  end
end
