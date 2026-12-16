count_files.sh — Bash-скрипт для підрахунку файлів.
count-files.spec — інструкція для створення RPM-пакета.
count-files-1.0.tar.gz — архів із вихідним скриптом.
count-files-1.0-1.fc45.noarch.rpm — готовий RPM-пакет.


sudo dnf install rpm-build rpmdevtools  -  встановлення інструментарію: rpm-build и rpmdevtools
rpmdev-setuptree  -  створення структури для збырки пакетыв
mkdir -p ~/rpmbuild/SOURCES/count-files-1.0  -  створення директорії для вихідних файлів.
cp count_files.sh ~/rpmbuild/SOURCES/count-files-1.0/  -  копіювання Bash-скрипта до директорії SOURCES.
cd ~/rpmbuild/SOURCES  -  перехід до директорії з вихідними файлами.
tar czvf count-files-1.0.tar.gz count-files-1.0  -  Створення стисненого архіву з вихідними файлами
cd ~/rpmbuild/SPECS  -  Перехід до директорії зі SPEC-файлами.
rpmbuild -ba count-files.spec  -  Збирання бінарного RPM-пакета та SRPM із використанням SPEC-файлу.
rpm -qip count-files-1.0-1.fc45.noarch.rpm  -  Перегляд інформації про RPM-пакет.
sudo rpm -ivh --nosignature count-files-1.0-1.fc45.noarch.rpm  -  встановлення локального пакета без перевірки цифрового підпису.
rpm -q count-files  -  перевірка наявності встановленого пакета.
count_files  -  Запуск встановленого Bash-скрипта.
sudo rpm -e count-files  -  Видалення пакета з системи.
