# Rails 8 + Kamal 배포 가이드

> Rails 8 프로젝트를 Kamal로 배포하는 완전한 가이드

## 📋 목차

1. [준비사항](#준비사항)
2. [초기 설정](#초기-설정)
3. [배포 실행](#배포-실행)
4. [배포 후 관리](#배포-후-관리)
5. [문제 해결](#문제-해결)

## 🛠 준비사항

### 필수 준비물
- [ ] **Docker Hub 계정** (무료)
- [ ] **VPS 서버** (DigitalOcean, Hetzner, AWS 등)
- [ ] **도메인** (선택사항, IP로도 가능)
- [ ] **SSH 키** (서버 접속용)

### 권장 서버 사양
```
OS: Ubuntu 24.04 LTS
CPU: 1 core 이상
RAM: 1GB 이상
Storage: 20GB 이상
```

## 🎯 초기 설정

### 1. Docker Hub 설정

1. [Docker Hub](https://hub.docker.com) 계정 생성
2. Personal Access Token 생성:
   - Settings → Security → Access Tokens
   - `New Access Token` 클릭
   - 권한: `Public Repo Read/Write`
   - 토큰을 안전한 곳에 저장

### 2. 서버 준비

```bash
# SSH 키를 서버에 추가
ssh-copy-id root@your-server-ip

# 서버에 Docker 설치 (Ubuntu 기준)
ssh root@your-server-ip
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

### 3. 로컬 환경 변수 설정

```bash
# Docker Hub 토큰 설정
export KAMAL_REGISTRY_PASSWORD=your-docker-hub-token

# 영구 설정 (선택사항)
echo 'export KAMAL_REGISTRY_PASSWORD=your-docker-hub-token' >> ~/.zshrc
source ~/.zshrc
```

### 4. Kamal 설정 파일 수정

#### `config/deploy.yml` 수정

```yaml
# 프로젝트 이름
service: rails8_estimate_figure

# Docker 이미지 이름 (your-dockerhub-username/rails8_estimate_figure)
image: your-dockerhub-username/rails8_estimate_figure

# 배포할 서버들
servers:
  web:
    - your-server-ip  # 실제 서버 IP 주소로 변경

# SSL 및 프록시 설정
proxy:
  ssl: true
  host: your-domain.com  # 실제 도메인으로 변경 (IP도 가능)

# Docker 레지스트리 인증
registry:
  username: your-dockerhub-username  # 실제 Docker Hub 사용자명으로 변경
  password:
    - KAMAL_REGISTRY_PASSWORD

# 환경 변수
env:
  secret:
    - RAILS_MASTER_KEY
  clear:
    SOLID_QUEUE_IN_PUMA: true
    RAILS_SERVE_STATIC_FILES: true
    RAILS_LOG_TO_STDOUT: true

# 아키텍처 설정 (M1/M2 Mac의 경우)
builder:
  arch: amd64  # 서버가 Intel/AMD인 경우
  # arch: arm64  # 서버가 ARM인 경우
```

#### `.kamal/secrets` 확인

```bash
# 현재 설정 확인
cat .kamal/secrets

# 내용이 다음과 같아야 함:
# KAMAL_REGISTRY_PASSWORD=$KAMAL_REGISTRY_PASSWORD
# RAILS_MASTER_KEY=$(cat config/master.key)
```

## 🚀 배포 실행

### 첫 번째 배포

```bash
# 1. 서버 초기 설정 및 앱 배포
kamal setup

# 2. 배포 진행 상황 확인
kamal logs -f
```

### 일반 배포 (코드 변경 후)

```bash
# 변경사항 배포
kamal deploy

# 특정 환경만 배포
kamal deploy -d production
```

## 🔧 배포 후 관리

### 유용한 명령어들

```bash
# 앱 상태 확인
kamal app info

# 로그 확인
kamal logs              # 전체 로그
kamal logs -f          # 실시간 로그
kamal logs --lines 100 # 최근 100줄

# Rails 콘솔 접속
kamal console

# 서버 셸 접속
kamal shell

# 데이터베이스 콘솔 접속
kamal dbc

# 앱 재시작
kamal app restart

# 배포 롤백
kamal app rollback
```

### 환경 변수 추가

```yaml
# config/deploy.yml에 추가
env:
  secret:
    - RAILS_MASTER_KEY
    - DATABASE_URL      # 새로운 시크릿 추가
  clear:
    SOLID_QUEUE_IN_PUMA: true
    NEW_ENV_VAR: value  # 새로운 환경변수 추가
```

```bash
# 환경변수 배포
kamal env push
```

## 🔍 문제 해결

### 자주 발생하는 문제들

#### 1. Docker 빌드 실패

```bash
# 로컬에서 Docker 빌드 테스트
docker build -t test-image .

# 캐시 클리어 후 재빌드
kamal build --clear-cache
```

#### 2. 서버 연결 실패

```bash
# SSH 연결 테스트
ssh root@your-server-ip

# SSH 키 권한 확인
chmod 600 ~/.ssh/id_rsa
```

#### 3. 환경변수 문제

```bash
# 시크릿 확인
kamal secrets

# 환경변수 확인
kamal app exec 'printenv'
```

#### 4. 포트 충돌

```bash
# 포트 사용 확인
kamal app exec 'netstat -tlnp'

# 프록시 재시작
kamal proxy restart
```

### 로그 디버깅

```bash
# 상세 로그 출력
kamal deploy --verbose

# 특정 서비스 로그
kamal accessory logs db  # 데이터베이스 로그
```

## 📊 성능 최적화

### 추천 설정

```yaml
# config/deploy.yml 추가 설정
env:
  clear:
    # Puma 설정
    WEB_CONCURRENCY: 2
    RAILS_MAX_THREADS: 5
    
    # 메모리 최적화
    RUBY_GC_HEAP_GROWTH_FACTOR: 1.1
    RUBY_GC_HEAP_INIT_SLOTS: 1000000
    
    # 로그 레벨
    RAILS_LOG_LEVEL: info
```

### 모니터링 설정

```bash
# 헬스체크 설정 (이미 Rails 8에 포함됨)
curl http://your-domain.com/up

# 서버 리소스 모니터링
kamal app exec 'top -n 1'
kamal app exec 'df -h'
```

## 📝 체크리스트

### 배포 전 체크리스트
- [ ] Docker Hub 계정 및 토큰 설정
- [ ] 서버 SSH 접속 확인
- [ ] `config/deploy.yml` 설정 완료
- [ ] 환경변수 설정 완료
- [ ] 로컬에서 `rails assets:precompile` 테스트

### 배포 후 체크리스트
- [ ] 웹사이트 정상 접속 확인
- [ ] SSL 인증서 적용 확인
- [ ] 데이터베이스 연결 확인
- [ ] 로그 확인 (에러 없음)
- [ ] 백업 설정 (선택사항)

## 🎉 완료!

이제 `kamal deploy` 명령어 하나로 언제든지 배포할 수 있습니다!

---

**참고 자료:**
- [Kamal 공식 문서](https://kamal-deploy.org/)
- [Rails 8 배포 가이드](https://guides.rubyonrails.org/getting_started.html)
- [Docker Hub 가이드](https://docs.docker.com/docker-hub/) 