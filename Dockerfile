# Image Jenkins officielle basée sur JDK17
FROM jenkins/jenkins:lts-jdk17

USER root

# ---- OPTIMISATIONS ----
# 1. Installer quelques outils utiles
RUN apt-get update && apt-get install -y \
    git \
    curl \
    vim \
    unzip \
    sudo \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 2. Optimisations JVM pour Jenkins
ENV JENKINS_JAVA_OPTIONS="-Xms512m -Xmx2048m -XX:+UseG1GC -XX:+UseStringDeduplication"

# Facultatif : ton dossier home custom pour meilleure perf SSD/mapping
ENV JENKINS_HOME="/var/jenkins_home"

# ---- INSTALLATION PLUGINS (optionnel mais recommandé) ----
# Ajoute ici les plugins que tu veux en une seule couche (gain de perf)
COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

# Permissions
RUN chown -R jenkins:jenkins /var/jenkins_home

USER jenkins

EXPOSE 8080
EXPOSE 50000

# Lance Jenkins
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/jenkins.sh"]
