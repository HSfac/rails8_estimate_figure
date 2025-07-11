# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)

# 견적 템플릿 생성
puts "견적 템플릿 생성 중..."

# 웹 애플리케이션 템플릿들
EstimateTemplate.create!([
  {
    name: "기본 웹 애플리케이션",
    description: "기본적인 웹 애플리케이션 개발을 위한 템플릿입니다. 로그인, 회원가입, 기본 CRUD 기능을 포함합니다.",
    category: "web_app",
    is_active: true,
    template_data: {
      "fields" => [
        {
          "name" => "project_type",
          "label" => "프로젝트 유형",
          "type" => "select",
          "options" => ["블로그", "포트폴리오", "커뮤니티", "뉴스 사이트", "기타"],
          "required" => true
        },
        {
          "name" => "features",
          "label" => "필요한 기능",
          "type" => "checkbox",
          "options" => ["사용자 로그인", "관리자 패널", "댓글 시스템", "검색 기능", "파일 업로드", "이메일 알림"],
          "required" => true
        },
        {
          "name" => "design_complexity",
          "label" => "디자인 복잡도",
          "type" => "select",
          "options" => ["심플", "보통", "복잡"],
          "required" => true
        }
      ],
      "base_modules" => ["사용자 인증", "반응형 디자인", "기본 CRUD", "데이터베이스 설계"],
      "estimated_hours" => 120,
      "estimated_weeks" => 6
    }
  },
  {
    name: "E-커머스 웹사이트",
    description: "온라인 쇼핑몰 구축을 위한 전문 템플릿입니다. 결제, 주문관리, 상품관리 기능을 포함합니다.",
    category: "ecommerce",
    is_active: true,
    template_data: {
      "fields" => [
        {
          "name" => "product_types",
          "label" => "판매 상품 유형",
          "type" => "checkbox",
          "options" => ["의류", "전자제품", "책", "음식", "디지털 상품", "서비스"],
          "required" => true
        },
        {
          "name" => "payment_methods",
          "label" => "결제 수단",
          "type" => "checkbox",
          "options" => ["신용카드", "무통장입금", "PayPal", "카카오페이", "네이버페이", "토스페이"],
          "required" => true
        },
        {
          "name" => "shipping_type",
          "label" => "배송 방식",
          "type" => "select",
          "options" => ["일반 배송", "당일 배송", "픽업", "디지털 배송"],
          "required" => true
        }
      ],
      "base_modules" => ["상품 관리", "장바구니", "결제 시스템", "주문 관리", "회원 관리", "관리자 패널"],
      "estimated_hours" => 200,
      "estimated_weeks" => 10
    }
  },
  {
    name: "기업 웹사이트",
    description: "기업 소개 및 서비스 홍보를 위한 웹사이트 템플릿입니다. 회사 소개, 서비스 소개, 문의 기능을 포함합니다.",
    category: "enterprise",
    is_active: true,
    template_data: {
      "fields" => [
        {
          "name" => "company_size",
          "label" => "회사 규모",
          "type" => "select",
          "options" => ["스타트업", "중소기업", "대기업"],
          "required" => true
        },
        {
          "name" => "required_pages",
          "label" => "필요한 페이지",
          "type" => "checkbox",
          "options" => ["회사 소개", "서비스 소개", "팀 소개", "뉴스/블로그", "채용 정보", "문의하기"],
          "required" => true
        },
        {
          "name" => "languages",
          "label" => "지원 언어",
          "type" => "select",
          "options" => ["한국어만", "한국어 + 영어", "다국어 (3개 이상)"],
          "required" => true
        }
      ],
      "base_modules" => ["CMS", "SEO 최적화", "문의 폼", "반응형 디자인", "관리자 패널"],
      "estimated_hours" => 80,
      "estimated_weeks" => 4
    }
  }
])

# 모바일 애플리케이션 템플릿들
EstimateTemplate.create!([
  {
    name: "기본 모바일 앱",
    description: "iOS/Android 기본 모바일 앱 개발 템플릿입니다. 로그인, 프로필 관리, 기본 기능을 포함합니다.",
    category: "mobile_app",
    is_active: true,
    template_data: {
      "fields" => [
        {
          "name" => "platforms",
          "label" => "플랫폼",
          "type" => "checkbox",
          "options" => ["iOS", "Android", "크로스 플랫폼"],
          "required" => true
        },
        {
          "name" => "app_type",
          "label" => "앱 유형",
          "type" => "select",
          "options" => ["네이티브", "하이브리드", "PWA"],
          "required" => true
        },
        {
          "name" => "core_features",
          "label" => "핵심 기능",
          "type" => "checkbox",
          "options" => ["사용자 로그인", "프로필 관리", "푸시 알림", "카메라 연동", "위치 서비스", "오프라인 지원"],
          "required" => true
        }
      ],
      "base_modules" => ["사용자 인증", "프로필 관리", "푸시 알림", "API 연동", "기본 UI/UX"],
      "estimated_hours" => 150,
      "estimated_weeks" => 8
    }
  },
  {
    name: "소셜 네트워킹 앱",
    description: "SNS 기능이 포함된 소셜 네트워킹 앱 개발 템플릿입니다. 피드, 팔로우, 메시징 기능을 포함합니다.",
    category: "social",
    is_active: true,
    template_data: {
      "fields" => [
        {
          "name" => "social_features",
          "label" => "소셜 기능",
          "type" => "checkbox",
          "options" => ["피드", "팔로우/팔로잉", "좋아요", "댓글", "메시징", "스토리", "라이브 스트리밍"],
          "required" => true
        },
        {
          "name" => "content_types",
          "label" => "콘텐츠 유형",
          "type" => "checkbox",
          "options" => ["텍스트", "이미지", "동영상", "음성", "문서"],
          "required" => true
        },
        {
          "name" => "monetization",
          "label" => "수익 모델",
          "type" => "select",
          "options" => ["광고", "유료 구독", "인앱 구매", "후원", "없음"],
          "required" => false
        }
      ],
      "base_modules" => ["사용자 관리", "피드 시스템", "메시징", "알림", "미디어 처리", "실시간 업데이트"],
      "estimated_hours" => 300,
      "estimated_weeks" => 15
    }
  },
  {
    name: "유틸리티 앱",
    description: "특정 기능에 특화된 유틸리티 앱 개발 템플릿입니다. 계산기, 변환기, 관리 도구 등을 포함합니다.",
    category: "utility",
    is_active: true,
    template_data: {
      "fields" => [
        {
          "name" => "utility_type",
          "label" => "유틸리티 유형",
          "type" => "select",
          "options" => ["계산기", "변환기", "관리 도구", "생산성 도구", "건강 관리", "기타"],
          "required" => true
        },
        {
          "name" => "data_storage",
          "label" => "데이터 저장",
          "type" => "select",
          "options" => ["로컬 저장만", "클라우드 동기화", "둘 다"],
          "required" => true
        },
        {
          "name" => "additional_features",
          "label" => "추가 기능",
          "type" => "checkbox",
          "options" => ["다크 모드", "위젯", "백업/복원", "내보내기", "알림", "테마"],
          "required" => false
        }
      ],
      "base_modules" => ["핵심 기능", "데이터 관리", "설정", "UI/UX", "도움말"],
      "estimated_hours" => 100,
      "estimated_weeks" => 5
    }
  }
])

puts "총 #{EstimateTemplate.count}개의 견적 템플릿이 생성되었습니다."
