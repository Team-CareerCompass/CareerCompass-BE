# 배포 (#7)

서버 한 대(램 2GB 이상, Ubuntu 22.04/24.04)에 네 컨테이너를 올린다. 밖으로 열리는 것은 Caddy 의 80·443 뿐이다.

| 서비스 | 무엇 | 밖으로 |
| --- | --- | --- |
| `caddy` | HTTPS 종단. Let's Encrypt 인증서를 자동으로 받고 갱신한다. SSE 는 버퍼 없이 흘린다 | 80, 443 |
| `app` | 이 저장소(BE). `prod` 프로파일, 업로드 파일은 `storage` 볼륨 | — |
| `ai` | CareerCompass-AI. 키가 없으면 스텁으로 뜬다 | — |
| `db` | PostgreSQL 16. 데이터는 `pgdata` 볼륨 | — |

두 저장소를 서버에서 직접 빌드한다(AI 의 GHCR 이미지는 비공개라 익명으로 받을 수 없다). 처음 빌드는 5~10분 걸린다.

## 처음 배포 — AWS Lightsail 기준

1. 인스턴스 만들기: 서울 리전, Linux/Unix → OS 전용 → **Ubuntu 24.04 LTS**, 요금제 **2GB 램**.
2. 인스턴스의 「네트워킹」 탭에서
   - 고정 IP 를 만들어 붙인다. 주소가 IP 로 정해지므로(아래) IP 가 바뀌면 앱 주소도 바뀐다.
   - IPv4 방화벽에 **HTTPS(443)** 규칙을 더한다. SSH(22)·HTTP(80)는 기본으로 열려 있다.
3. SSH 로 들어가 한 줄을 실행한다.

   ```bash
   curl -fsSL https://raw.githubusercontent.com/Team-CareerCompass/CareerCompass-BE/main/deploy/setup.sh | sudo bash
   ```

4. 마지막 줄의 `https://<주소>/api/v1/` 를 FE 의 `BASE_URL_PROD` 로 넘긴다(FE 는 HTTPS 만 허용한다).

주소는 따로 정하지 않으면 공인 IP 로 `<IP 대시>.sslip.io` 를 쓴다(예: `3-38-1-2.sslip.io`). 도메인이 있으면 A 레코드를 서버 IP 로 걸고, 처음 실행할 때 `DOMAIN=api.example.com` 을 앞에 붙이거나 `deploy/.env` 의 `DOMAIN` 을 고친다.

## 설정 값

`setup.sh` 가 처음 한 번 만든다. 둘 다 권한 600, 커밋하지 않는다.

| 파일 | 값 |
| --- | --- |
| `deploy/.env` | `DOMAIN`, `DB_PASSWORD`·`JWT_SECRET`(무작위), `GOOGLE_WEB_CLIENT_ID` |
| `deploy/ai.env` | `CC_HCX_API_KEY`, 기능별 모델, 비용 상한 — [`ai.env.example`](ai.env.example) |

값을 바꾼 뒤에는 `cd /srv/careercompass/CareerCompass-BE/deploy && sudo docker compose up -d` 로 다시 띄운다. **`DB_PASSWORD` 는 처음 값에서 바꾸지 않는다** — DB 볼륨이 첫 기동 때의 비밀번호로 만들어진다.

## 갱신

```bash
sudo /srv/careercompass/CareerCompass-BE/deploy/setup.sh
```

두 저장소를 원격 `main` 으로 맞추고 다시 빌드한다. 다른 브랜치는 `BE_BRANCH=…`·`AI_BRANCH=…` 를 앞에 붙인다.

## 운영

| 할 일 | 명령 (`deploy/` 에서) |
| --- | --- |
| 상태 | `sudo docker compose ps` |
| 로그 | `sudo docker compose logs -f app` (`ai`, `caddy`, `db`) |
| 백업 | 매일 03:30 `backup.sh` 가 `/srv/careercompass/backups` 에 남긴다(7일 보관) |
| 복원 | `gunzip -c <파일> \| sudo docker compose exec -T db psql -U careercompass careercompass` |
| 내리기 | `sudo docker compose down` (볼륨은 남는다. `-v` 를 붙이면 데이터까지 지운다) |

PR 마다 `deploy-check` 워크플로가 같은 compose 를 GitHub 러너에서 띄워 HTTPS 헬스체크까지 확인한다.
