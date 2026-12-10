#!/usr/bin/env bash
# CareerCompass 서버 설치·갱신 (#7) — Ubuntu 22.04/24.04 에서 root 로 실행한다. 여러 번 돌려도 된다.
#
#   처음:  curl -fsSL https://raw.githubusercontent.com/Team-CareerCompass/CareerCompass-BE/main/deploy/setup.sh | sudo bash
#   갱신:  sudo /srv/careercompass/CareerCompass-BE/deploy/setup.sh      (두 저장소를 최신 main 으로 받아 다시 빌드)
#
# 하는 일: 스왑 2GB → Docker 설치 → 두 저장소 받기 → 비밀값 만들기(처음 한 번) → 빌드·기동 → HTTPS 확인 → 매일 DB 백업 등록.
set -euo pipefail

ROOT=${ROOT:-/srv/careercompass}
BE_BRANCH=${BE_BRANCH:-main}
AI_BRANCH=${AI_BRANCH:-main}
ORG_URL=https://github.com/Team-CareerCompass

log() { printf '\n== %s\n' "$*"; }

if [ "$(id -u)" -ne 0 ]; then
  echo "root 로 실행한다: sudo $0" >&2
  exit 1
fi

log "스왑 — 램 2GB 에서 Gradle 빌드와 세 서비스가 OOM 나지 않게"
if ! swapon --show | grep -q '/swapfile'; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile >/dev/null
  swapon /swapfile
  grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi
swapon --show

log "Docker"
if ! command -v docker >/dev/null || ! docker compose version >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -q
  apt-get install -yq ca-certificates curl git openssl
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    > /etc/apt/sources.list.d/docker.list
  apt-get update -q
  apt-get install -yq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
systemctl enable --now docker >/dev/null
docker compose version

log "저장소 — $ROOT"
mkdir -p "$ROOT"
sync_repo() { # 이름 브랜치 — 서버 사본은 늘 원격 브랜치와 같게 맞춘다(서버에서 코드를 고치지 않는다)
  local dir="$ROOT/$1"
  if [ -d "$dir/.git" ]; then
    git -C "$dir" fetch -q origin "$2"
    git -C "$dir" checkout -q -B "$2" "origin/$2"
  else
    git clone -q --branch "$2" "$ORG_URL/$1.git" "$dir"
  fi
  echo "$1 $(git -C "$dir" log -1 --format='%h %ad %s' --date=short)"
}
sync_repo CareerCompass-BE "$BE_BRANCH"
sync_repo CareerCompass-AI "$AI_BRANCH"

DEPLOY="$ROOT/CareerCompass-BE/deploy"
cd "$DEPLOY"

log "비밀값 — deploy/.env, deploy/ai.env (있으면 그대로 둔다)"
if [ ! -f .env ]; then
  domain=${DOMAIN:-}
  if [ -z "$domain" ]; then
    ip=$(curl -fsS https://checkip.amazonaws.com | tr -d '[:space:]')
    domain="$(echo "$ip" | tr . -).sslip.io"
  fi
  umask 077
  cat > .env <<EOF
DOMAIN=$domain
DB_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 32)
GOOGLE_WEB_CLIENT_ID=${GOOGLE_WEB_CLIENT_ID:-}
EOF
  echo "만들었다: $DEPLOY/.env"
fi
if [ ! -f ai.env ]; then
  install -m 600 ai.env.example ai.env
  echo "만들었다: $DEPLOY/ai.env — HCX 키는 비어 있다(AI 는 스텁으로 뜬다)"
fi
DOMAIN=$(grep -E '^DOMAIN=' .env | cut -d= -f2-)

log "빌드·기동 — 처음에는 BE 빌드에 5~10분 걸린다"
docker compose up -d --build --remove-orphans
docker compose ps

log "확인 — https://$DOMAIN/api/v1/actuator/health"
ok=
for _ in $(seq 1 60); do
  if curl -fsS --max-time 5 "https://$DOMAIN/api/v1/actuator/health"; then ok=1; break; fi
  sleep 5
done
echo
if [ -z "$ok" ]; then
  echo "5분 안에 HTTPS 응답이 없다. 443 포트가 열려 있는지, 'docker compose -f $DEPLOY/compose.yml logs caddy app' 를 본다." >&2
  exit 1
fi

log "매일 03:30 DB 백업 등록 (7일 보관)"
chmod +x "$DEPLOY/backup.sh"
echo "30 3 * * * root $DEPLOY/backup.sh >> /var/log/careercompass-backup.log 2>&1" > /etc/cron.d/careercompass-backup

log "끝 — 앱의 BASE_URL_PROD 에 넣을 주소: https://$DOMAIN/api/v1/"
