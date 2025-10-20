FROM eclipse-temurin:17-jdk-alpine
WORKDIR /app
COPY tasks-api.jar .
EXPOSE 8080
ENTRYPOINT ["java","-jar","tasks-api.jar"]
