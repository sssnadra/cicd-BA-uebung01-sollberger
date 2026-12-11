# ===== STAGE 1: Build =====
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app

#Abhängigkeiten & Quellcode
COPY pom.xml .
COPY src ./src

# Baue und liste auf, damit wir sehen, was im target/ liegt
#RUN mvn -B -DskipTests=false package && ls -la target <--Ex3

#Ex4: # Baut die Anwendung als JAR und kopiert die Laufzeitabhängigkeiten nach target/dependency/.
RUN mvn -B package dependency:copy-dependencies -DincludeScope=runtime


# ===== STAGE 2: Runtime =====
#zweites schlankeres Image
FROM eclipse-temurin:17-jre 

# Ex4: kopiert die Abhängigkeiten in ein eigenes Verzeichnis,damit wir sie im Classpath referenzieren können
COPY --from=build /app/target/dependency/ /app/lib/
WORKDIR /app

# Kopiere das erzeugte JAR aus target nach /app/app.jar
COPY --from=build /app/target/*.jar /app/app.jar


# Wenn kein Main-Manifest vorhanden ist: starte per FQCN - fully qualified name (deine Main-Klasse)
#ENTRYPOINT ["java","-cp","/app/app.jar","com.example.cicd.App"] <--Ex3

#Ex4: neue ENTRYPOINT, die die Abhängigkeiten im Classpath referenziert
ENTRYPOINT ["java","-cp","/app/app.jar:/app/lib/*","com.example.cicd.App"]


# Falls deine App ein HTTP-Server ist, öffne den Port:
# EXPOSE 8080
