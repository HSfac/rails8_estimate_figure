class GenerateTemplateEstimateJob < ApplicationJob
  queue_as :default

  def perform(project, template, user_inputs, prompt)
    # RequirementAnalyzer 서비스를 사용하여 GPT 응답 생성
    analyzer = RequirementAnalyzer.new
    
    begin
      # GPT 응답 생성 (템플릿 전용 모델 사용)
      response = analyzer.analyze_for_template(prompt, template, user_inputs)
      
      # 템플릿 기반 응답 메시지 생성
      assistant_message = project.messages.create!(
        content: response[:response],
        role: 'assistant'
      )
      
      # 견적 정보가 포함된 경우 견적서 생성
      if response[:modules].present? || template.template_data['base_modules'].present?
        modules = response[:modules] || template.template_data['base_modules'] || []
        estimate = EstimateBuilder.new(project, modules).build
        
        # 템플릿 정보를 견적에 연결
        estimate.update(
          description: "#{template.name} 템플릿 기반 견적서",
          notes: build_template_notes(template, user_inputs)
        )
        
        # 견적 정보를 포함한 추가 메시지 생성
        estimate_message = project.messages.create!(
          content: build_template_estimate_message(template, estimate, response[:reasoning]),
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
        content: "죄송합니다. 템플릿 견적 생성 중 오류가 발생했습니다. 다시 시도해주세요. 🛠️",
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

  def build_template_notes(template, user_inputs)
    notes = "템플릿: #{template.name}\n"
    notes += "카테고리: #{template.category_name}\n"
    notes += "사용자 입력:\n"
    
    user_inputs.each do |key, value|
      if value.is_a?(Array)
        notes += "- #{key}: #{value.join(', ')}\n"
      else
        notes += "- #{key}: #{value}\n"
      end
    end
    
    notes
  end

  def build_template_estimate_message(template, estimate, reasoning = "")
    <<~MESSAGE
      📋 **#{template.name} 템플릿 기반 견적서가 생성되었습니다!**
      
      **카테고리**: #{template.category_name}
      **총 견적 금액**: ₩#{number_with_delimiter(estimate.total_cents / 100)}
      
      **상세 내역:**
      #{estimate.estimate_line_items.map { |item| "• #{item.description}: ₩#{number_with_delimiter(item.amount_cents / 100)}" }.join("\n")}
      
      #{"**분석 근거:**\n#{reasoning}\n" if reasoning.present?}
      
      **예상 개발 기간**: #{template.template_data.dig('estimated_weeks') || 8}주
      
      **포함된 기본 기능**:
      #{(template.template_data['base_modules'] || []).map { |mod| "• #{mod}" }.join("\n")}
      
      ---
      📄 [견적서 PDF 다운로드](/projects/#{estimate.project_id}/estimate.pdf)
      💬 추가 문의사항이 있으시면 언제든 말씀해주세요!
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

  def number_with_delimiter(number)
    number.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
  end
end
