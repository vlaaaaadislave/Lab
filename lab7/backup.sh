#!/bin/sh

while true; do
    file="/backups/jenkins_home-$(date +%Y-%m-%d_%H-%M).tar.gz"

    tar -czf "$file" -C /var/jenkins_home --exclude=./workspace --exclude=./plugins .
    echo "Створено $file"

    ls -1t /backups/jenkins_home-*.tar.gz | tail -n +8 | xargs -r rm -f

    sleep 86400
done
