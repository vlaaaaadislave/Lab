#!/bin/sh
# Самостійне завдання 3: раз на добу пакуємо jenkins_home в архів

while true; do
    file="/backups/jenkins_home-$(date +%Y-%m-%d_%H-%M).tar.gz"

    # workspace (тимчасові файли збірок) і plugins (їх багато, можна встановити знову) не копіюємо
    tar -czf "$file" -C /var/jenkins_home --exclude=./workspace --exclude=./plugins .
    echo "Створено $file"

    # Лишаємо тільки 7 найновіших архівів
    ls -1t /backups/jenkins_home-*.tar.gz | tail -n +8 | xargs -r rm -f

    sleep 86400   # 86400 секунд = 1 доба
done
