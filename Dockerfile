# ==========================================================
# Stage 1: Build Spring Boot fat JAR with Maven Wrapper
# Copies pom.xml + mvnw + .mvn/ first for optimal Docker layer caching.
# ==========================================================
FROM eclipse-temurin:21-jdk-jammy AS builder
WORKDIR /app

COPY pom.xml mvnw ./
COPY .mvn/ .mvn/
RUN chmod +x mvnw && ./mvnw -B dependency:go-offline

COPY src/ src/
RUN ./mvnw -B clean package -DskipTests

# ==========================================================
# Stage 2: Minimal runtime image (JRE 21 + FFmpeg, NO Python/OpenCV)
# ==========================================================
FROM eclipse-temurin:21-jre-jammy AS runtime
WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/*.jar app.jar

ENV SERVER_PORT=8080
ENV JAVA_TOOL_OPTIONS="-Djava.awt.headless=true -Xmx512m"
EXPOSE 8080

ENTRYPOINT ["java", "-Djava.awt.headless=true", "-jar", "/app/app.jar"]
