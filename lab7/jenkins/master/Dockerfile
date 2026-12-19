FROM jenkins/jenkins:lts

USER root

# Встановлення необхідних пакетів
RUN apt-get update && apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Встановлення Docker CLI
RUN curl -fsSL https://get.docker.com | sh

# Jenkins працює від root, а файли в jenkins_home (диск Windows) належать користувачу jenkins.
# Git тоді вважає папки «чужими» (dubious ownership), тому дозволяємо йому працювати з будь-якою
RUN git config --system --add safe.directory '*'

# Повернення до користувача jenkins
USER jenkins

# Встановлення плагінів
RUN jenkins-plugin-cli --plugins \
    git \
    workflow-aggregator \
    docker-workflow \
    blueocean
