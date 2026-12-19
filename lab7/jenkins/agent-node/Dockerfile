FROM jenkins/inbound-agent:latest

USER root

# Самостійне завдання 1: агент з інструментами для Node.js (JavaScript)
RUN apt-get update && apt-get install -y \
    nodejs \
    npm \
    && rm -rf /var/lib/apt/lists/*

USER jenkins
