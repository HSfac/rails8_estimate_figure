# EstimatePro - 자동 견적 생성 시스템

Rails 8을 기반으로 한 모바일·웹 앱 개발 견적 자동 생성 시스템입니다.

## 기능

- **사용자 인증**: Devise를 이용한 이메일 로그인/로그아웃
- **프로젝트 관리**: 프로젝트 생성, 수정, 삭제 (CRUD)
- **요구사항 분석**: 이미지 + 텍스트 업로드 및 GPT 분석
- **실시간 견적**: Turbo Stream을 이용한 실시간 견적 계산
- **PDF 생성**: 전문적인 견적서 PDF 다운로드

## 기술 스택

- **Backend**: Ruby 3.3.5, Rails 8.0.2
- **Frontend**: Hotwire Turbo, Tailwind CSS
- **Database**: PostgreSQL
- **AI**: OpenAI GPT-3.5-turbo
- **PDF**: Grover (Puppeteer 기반)
- **Authentication**: Devise
- **File Upload**: ActiveStorage

## 설치 및 실행

### 로컬 개발

1. 저장소 클론
```bash
git clone <repository-url>
cd rails8_estimate_figure
```

2. 의존성 설치
```bash
bundle install
npm install
```

3. 환경 변수 설정
```bash
# .env 파일 생성
echo "OPENAI_API_KEY=your_openai_api_key_here" > .env
```

4. 데이터베이스 설정
```bash
rails db:create
rails db:migrate
```

5. 개발 서버 실행
```bash
./bin/dev
```

### Render 배포

1. Render 계정 생성 및 GitHub 연결
2. 환경 변수 설정:
   - `OPENAI_API_KEY`: OpenAI API 키
   - `RAILS_MASTER_KEY`: Rails master key
3. render.yaml 파일을 기반으로 자동 배포

## 사용 방법

1. **회원가입/로그인**: 이메일과 비밀번호로 가입/로그인
2. **프로젝트 생성**: 새 프로젝트 생성 및 기본 정보 입력
3. **요구사항 추가**: 텍스트 설명과 참고 이미지 업로드
4. **자동 견적**: GPT 분석을 통한 자동 견적 생성
5. **PDF 다운로드**: 완성된 견적서 PDF 다운로드

## API 명세

| Method | Path | Description |
|--------|------|-------------|
| POST | `/users` | 회원가입 |
| POST | `/projects` | 프로젝트 생성 |
| POST | `/projects/:id/requirements` | 요구사항 추가 |
| GET | `/projects/:id/estimate.pdf` | 견적서 PDF 다운로드 |

## 견적 계산 방식

- **기본 요율**: $80/시간
- **모듈별 시간 할당**: 각 기능별 예상 개발 시간
- **복잡도 가중치**: 단순(0.8x), 보통(1.0x), 복잡(1.5x)
- **리스크 버퍼**: 10% 추가

## 라이선스

MIT License

## 기여

Pull Request는 언제나 환영입니다. 큰 변경사항의 경우 먼저 Issue를 생성해 주세요.

## 문의

문의사항이 있으시면 Issue를 생성해 주세요.
