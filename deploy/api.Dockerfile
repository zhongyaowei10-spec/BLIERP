FROM maven:3.9-eclipse-temurin-8 AS builder
WORKDIR /build
COPY jshERP-boot/pom.xml ./
COPY jshERP-boot/src/ ./src/
COPY deploy/application.yml ./src/main/resources/application.yml
RUN --mount=type=cache,target=/root/.m2/repository \
    mvn -B -ntp -Dmaven.test.skip=true -Dassembly.skipAssembly=true package && test -s target/jshERP.jar

FROM eclipse-temurin:8-jre-jammy
WORKDIR /opt/jshERP
RUN mkdir -p /opt/tmp/tomcat upload export logs plugins pluginConfig \
    && chown -R 10001:10001 /opt/tmp /opt/jshERP
COPY --from=builder /build/target/jshERP.jar ./app.jar
COPY deploy/check.sh ./check.sh
RUN sed -i 's/\r$//' check.sh
USER 10001:10001
EXPOSE 9999
ENTRYPOINT ["java","-Xms128m","-Xmx768m","-Djava.awt.headless=true","-Dfile.encoding=UTF-8","-Duser.timezone=Asia/Shanghai","-Dlogs.home=/opt/jshERP/logs","-jar","app.jar"]

