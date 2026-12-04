FROM maven:3.9-eclipse-temurin-25 AS builder
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn -B clean package
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=builder /app/target/app.jar app.jar
USER 10001:10001
EXPOSE 7071
ENTRYPOINT ["java", "-jar", "app.jar"]
