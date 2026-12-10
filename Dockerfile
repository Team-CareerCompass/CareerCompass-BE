# ---- build ----
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app
COPY gradlew settings.gradle.kts build.gradle.kts gradle.properties ./
COPY gradle gradle
# gradle.properties 의 -Xmx2g 는 개발 PC 기준이다. 램 2GB 서버에서 빌드해도 OOM 나지 않게 낮춘다 (#7)
ENV GRADLE_JVMARGS="-Dorg.gradle.jvmargs=-Xmx1g -Dfile.encoding=UTF-8"
# 의존성 레이어 캐시 (소스 변경 시 재다운로드 방지)
RUN ./gradlew --no-daemon $GRADLE_JVMARGS dependencies --quiet || true
COPY src src
RUN ./gradlew --no-daemon $GRADLE_JVMARGS bootJar

# ---- runtime ----
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S app && adduser -S app -G app
WORKDIR /app
# 과거 지원서 파일 저장소(app.storage.local-dir 기본값 storage → /app/storage).
# WORKDIR 은 root 소유로 만들어져 app 사용자가 쓸 수 없으므로 미리 만들어 넘겨 준다.
# 이 자리에 이름 있는 볼륨을 붙이면 Docker 가 이 소유권을 볼륨에 그대로 옮긴다 (deploy/compose.yml).
RUN mkdir -p /app/storage && chown app:app /app/storage
USER app
COPY --from=build /app/build/libs/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
