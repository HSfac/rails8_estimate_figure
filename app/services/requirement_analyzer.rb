class RequirementAnalyzer
  include ActiveModel::Model
  include ActiveModel::Attributes
  
  TIMEOUT_SECONDS = 15
  
  def self.call(text)
    new(text: text).analyze
  end
  
  attr_accessor :text
  
  def analyze
    return fallback_response if text.blank?
    
    begin
              response = client.chat(
          parameters: {
            model: "gpt-4o", # OpenAI GPT-4o 모델 사용 (빠른 응답)
            messages: [
              {
                role: "system",
                content: system_prompt
              },
              {
                role: "user",
                content: text
              }
            ],
            temperature: 0.3,
            max_tokens: 500
          }
        )
      
      parse_response(response)
    rescue => e
      Rails.logger.error "GPT API Error: #{e.message}"
      fallback_response
    end
  end
  
  def analyze_for_chat(prompt, selected_model = 'gpt-4o')
    return fallback_chat_response if prompt.blank?
    
    begin
      Rails.logger.info "OpenAI API 호출 시작 - 모델: #{selected_model}"
      Rails.logger.info "시스템 프롬프트 길이: #{chat_system_prompt(selected_model).length}"
      Rails.logger.info "사용자 프롬프트 길이: #{prompt.length}"
      
      response = client.chat(
        parameters: {
          model: selected_model, # 선택된 모델 사용
          messages: [
            {
              role: "system",
              content: chat_system_prompt(selected_model)
            },
            {
              role: "user",
              content: prompt
            }
          ],
          temperature: 0.7,
          max_tokens: 800
        }
      )
      
      parse_chat_response(response)
    rescue => e
      Rails.logger.error "GPT API Error: #{e.message}"
      Rails.logger.error "Error details: #{e.backtrace.first(5).join("\n")}"
      Rails.logger.error "API Key present: #{ENV['OPENAI_API_KEY'].present?}"
      Rails.logger.error "Selected model: #{selected_model}"
      fallback_chat_response
    end
  end

  def analyze_for_template(prompt, template, user_inputs, selected_model = 'gpt-4o')
    return fallback_chat_response if prompt.blank?
    
    begin
      Rails.logger.info "템플릿 기반 OpenAI API 호출 시작 - 모델: #{selected_model}"
      Rails.logger.info "템플릿: #{template.name} (#{template.category})"
      Rails.logger.info "사용자 입력 개수: #{user_inputs.keys.count}"
      
      response = client.chat(
        parameters: {
          model: selected_model,
          messages: [
            {
              role: "system", 
              content: template_system_prompt(template)
            },
            {
              role: "user",
              content: prompt
            }
          ],
          temperature: 0.5, # 템플릿은 좀 더 일관된 결과를 위해 낮은 temperature
          max_tokens: 1200 # 템플릿은 더 상세한 응답이 필요
        }
      )
      
      parse_template_response(response, template)
    rescue => e
      Rails.logger.error "Template GPT API Error: #{e.message}"
      Rails.logger.error "Template: #{template.name}"
      Rails.logger.error "User inputs: #{user_inputs.inspect}"
      fallback_chat_response
    end
  end
  
  private
  
  def client
    @client ||= OpenAI::Client.new(
      access_token: ENV["OPENAI_API_KEY"],
      request_timeout: TIMEOUT_SECONDS
    )
  end
  
  def system_prompt
    <<~PROMPT
      You are a senior Rails estimator analyzing project requirements.
      
      Based on the user's requirements, identify the main modules/features needed and provide a brief summary.
      
      Return your response in the following JSON format:
      {
        "modules": ["login", "file_upload", "dashboard", "etc"],
        "summary": "Brief summary of the requirements",
        "complexity": "simple|medium|complex"
      }
      
      Keep the response concise and focused on the key technical requirements.
    PROMPT
  end
  
  def chat_system_prompt(selected_model = 'gpt-4o')
    "당신은 앱 개발 견적 전문가입니다. 사용자와 친근하게 대화하며 요구사항을 파악하고 견적을 제공합니다."
  end

  def template_system_prompt(template)
    <<~PROMPT
      당신은 #{template.category_name} 전문 개발 견적 전문가입니다.
      
      #{template.name} 템플릿을 기반으로 정확하고 상세한 견적을 제공해야 합니다.
      
      템플릿 정보:
      - 카테고리: #{template.category_name}
      - 설명: #{template.description}
      - 기본 포함 기능: #{(template.template_data['base_modules'] || []).join(', ')}
      - 예상 기본 시간: #{template.template_data['estimated_hours'] || 100}시간
      
      응답할 때는 다음 사항을 고려해주세요:
      1. 템플릿의 기본 기능들을 반드시 포함
      2. 사용자가 추가로 요청한 기능들을 분석하여 포함
      3. 현실적이고 정확한 개발 시간 및 비용 산정
      4. #{template.category_name} 분야의 최신 기술 트렌드 반영
      5. 단계별 개발 일정 제안
      
      한국어로 친근하고 전문적인 톤으로 응답해주세요.
    PROMPT
  end
  
  def parse_response(response)
    content = response.dig("choices", 0, "message", "content")
    
    if content.present?
      # JSON 응답을 파싱하려고 시도
      begin
        parsed = JSON.parse(content)
        return parsed if parsed.is_a?(Hash) && parsed["modules"].is_a?(Array)
      rescue JSON::ParserError
        # JSON 파싱에 실패하면 텍스트로 반환
      end
    end
    
    # 파싱에 실패하면 기본 응답 반환
    {
      "modules" => ["unparsed"],
      "summary" => content || "Unable to parse requirements",
      "complexity" => "medium"
    }
  end
  
  def parse_chat_response(response)
    content = response.dig("choices", 0, "message", "content")
    
    if content.present?
      # JSON 부분 추출 시도
      json_match = content.match(/JSON_START\s*(\{.*?\})\s*JSON_END/m)
      
      if json_match
        begin
          parsed = JSON.parse(json_match[1])
          # JSON 부분을 제거한 응답 텍스트
          response_text = content.gsub(/JSON_START\s*\{.*?\}\s*JSON_END/m, '').strip
          
          return {
            response: response_text,
            modules: parsed["modules"] || [],
            complexity: parsed["complexity"] || "medium",
            reasoning: parsed["reasoning"] || ""
          }
        rescue JSON::ParserError
          # JSON 파싱 실패 시 전체 텍스트 반환
        end
      end
    end
    
    # 파싱에 실패하면 전체 텍스트를 응답으로 반환
    {
      response: content || "죄송합니다. 응답을 처리할 수 없습니다.",
      modules: [],
      complexity: "medium"
    }
  end
  
  def fallback_response
    {
      "modules" => ["unparsed"],
      "summary" => "Unable to analyze requirements at this time",
      "complexity" => "medium"
    }
  end
  
  def parse_template_response(response, template)
    content = response.dig("choices", 0, "message", "content")
    
    if content.present?
      # JSON 부분 추출 시도 (기존과 동일)
      json_match = content.match(/JSON_START\s*(\{.*?\})\s*JSON_END/m)
      
      if json_match
        begin
          parsed = JSON.parse(json_match[1])
          response_text = content.gsub(/JSON_START\s*\{.*?\}\s*JSON_END/m, '').strip
          
          return {
            response: response_text,
            modules: parsed["modules"] || template.template_data['base_modules'] || [],
            complexity: parsed["complexity"] || template.template_data['complexity'] || "medium",
            reasoning: parsed["reasoning"] || "",
            template_based: true
          }
        rescue JSON::ParserError
          # JSON 파싱 실패 시 템플릿 기본값 사용
        end
      end
    end
    
    # 파싱에 실패하면 템플릿 기본값과 함께 응답
    {
      response: content || "템플릿 기반 견적을 준비하고 있습니다.",
      modules: template.template_data['base_modules'] || [],
      complexity: template.template_data['complexity'] || "medium",
      template_based: true
    }
  end

  def fallback_chat_response
    {
      response: "죄송합니다. 일시적인 오류가 발생했습니다. 다시 시도해주세요.",
      modules: [],
      complexity: "medium"
    }
  end
end 