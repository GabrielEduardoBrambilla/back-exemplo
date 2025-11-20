FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app
COPY pom.xml .
COPY src ./src

RUN mvn clean package -DskipTests

FROM tomcat:11-jre17-temurin

# Remove aplicações padrão do Tomcat
RUN rm -rf /usr/local/tomcat/webapps/*

# Cria diretório para SSL
RUN mkdir -p /opt/tomcat/ssl

# Copia os certificados SSL (você precisará copiar seus certificados para o contexto de build)
COPY fullchain.pem /opt/tomcat/ssl/
COPY wildcard.key /opt/tomcat/ssl/

# Script para converter certificados PEM para PKCS12 (será executado no entrypoint)
RUN apt-get update && apt-get install -y openssl && rm -rf /var/lib/apt/lists/*

# Copia o WAR gerado
COPY --from=build /app/target/demo.war /usr/local/tomcat/webapps/ROOT.war

# Configura o server.xml do Tomcat para usar SSL
COPY server.xml /usr/local/tomcat/conf/server.xml

# Cria script de entrypoint para converter certificados
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 8443

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["catalina.sh", "run"]
