FROM jenkins/inbound-agent:latest

USER root

# Самостійне завдання 1: агент з інструментами для Python
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

USER jenkins
