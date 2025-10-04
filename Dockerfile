# Etapa 1: build con Maven + Temurin JDK 21
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
# Copiamos POM y bajamos dependencias (cache)
COPY pom.xml .
RUN mvn -q -e -B -DskipTests dependency:go-offline
# Copiamos el código y construimos el jar ejecutable
COPY src ./src
RUN mvn -q -e -B -DskipTests clean package spring-boot:repackage

# Etapa 2: runtime con JRE ligero (Temurin 21)
FROM eclipse-temurin:21-jre
WORKDIR /app
# Puerto interno de la app
EXPOSE 8080
# Copiamos el jar construido (Spring Boot genera target/demo-0.0.1-SNAPSHOT.jar)
COPY --from=build /app/target/demo-0.0.1-SNAPSHOT.jar /app/app.jar
# Arranque
ENTRYPOINT ["java","-jar","/app/app.jar"]
