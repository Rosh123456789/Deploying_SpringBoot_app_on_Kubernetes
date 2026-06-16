FROM eclipse-temurin:11-jre

EXPOSE 8080

ADD target/springboot-crud-k8s.jar app.jar

ENTRYPOINT ["java","-jar","app.jar"]
