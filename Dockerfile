# Image de l'application Spring Boot (backend)
# Le JAR est construit avant par Maven (mvn package) dans le pipeline Jenkins.
FROM eclipse-temurin:17-jre-alpine

LABEL maintainer="Mohamed Hedi SLITI <mohamedhedi.sliti@esprit.tn>" \
      projet="4SSA15 - Gestion des projets"

WORKDIR /app

# Utilisateur non root (bonne pratique de securite)
RUN addgroup -S spring && adduser -S spring -G spring
COPY target/*.jar app.jar
RUN chown spring:spring app.jar
USER spring

ENV JAVA_OPTS="-Xms128m -Xmx256m"
EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=5s --start-period=60s --retries=5 \
  CMD wget -qO- http://localhost:8080/actuator/health | grep -q '"status":"UP"' || exit 1

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
