class Message < ApplicationRecord
  belongs_to :project
  
  # 파일 첨부 기능
  has_many_attached :attachments
  
  enum :role, { user: 0, assistant: 1, system: 2 }
  
  validates :content, presence: true, unless: :has_attachments?
  validates :role, presence: true
  
  # 메시지 내용이나 첨부 파일 중 하나는 있어야 함
  validate :content_or_attachments_present
  
  scope :conversation_order, -> { order(:created_at) }
  
  # 사용 가능한 AI 모델 목록
  AVAILABLE_MODELS = [
    ['OpenAI o3 (고급 추론)', 'o3'],
    ['GPT-4o (빠른 응답)', 'gpt-4o'],
    ['GPT-4 Turbo', 'gpt-4-turbo'],
    ['GPT-3.5 Turbo (경제적)', 'gpt-3.5-turbo']
  ].freeze
  
  # 기본 모델
  def ai_model
    super || 'o3'
  end
  
  # 첨부 파일이 있는지 확인
  def has_attachments?
    attachments.attached?
  end
  
  # 이미지 파일인지 확인
  def image_attachment?(attachment)
    attachment.content_type.start_with?('image/')
  end
  
  # 파일 크기 포맷팅
  def formatted_file_size(attachment)
    bytes = attachment.byte_size
    return '0 Bytes' if bytes.zero?
    
    k = 1024
    sizes = ['Bytes', 'KB', 'MB', 'GB']
    i = Math.floor(Math.log(bytes) / Math.log(k))
    "#{(bytes / k**i).round(2)} #{sizes[i]}"
  end
  
  private
  
  def content_or_attachments_present
    if content.blank? && !has_attachments?
      errors.add(:base, "메시지 내용이나 첨부 파일 중 하나는 있어야 합니다")
    end
  end
end
