# Linux Lab Scripts

Скрипти, пакети й нотатки до лабораторних робіт з курсу **«Системне програмування та адміністрування ОС»**.

Головний проєкт курсу — `count-files`, Bash-утиліта, яка рахує звичайні файли в директорії. У лаб. 2 це простий скрипт, у лаб. 3 він потрапляє на GitHub, у лаб. 4 і 5 стає RPM- і DEB-пакетом, а в лаб. 6 обидва пакети збираються автоматично через GitHub Actions.

---

## Лаб. 1 — Обліковий запис на GitHub

Створено обліковий запис GitHub. Щоб працювати з репозиторієм без пароля, згенеровано SSH-ключ і додано його на GitHub, а в Git вказано ім'я та email.

```bash
ssh-keygen -t ed25519 -C "vladnasinnuk@gmail.com"   # створити пару ключів
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub        # цей ключ додається в Settings -> SSH and GPG keys
ssh -T git@github.com            # перевірка підключення
git config --global user.name  "Vlad Nasinnuk"
git config --global user.email "vladnasinnuk@gmail.com"
```

Приватний ключ `~/.ssh/id_ed25519` залишається на комп'ютері, а GitHub отримує тільки публічний (`.pub`). Під час `git push` GitHub перевіряє, що в нас є відповідний приватний ключ, тому пароль не потрібен.

### Самостійні завдання

1. **Перший репозиторій** — цей репозиторій.
2. **README.md** — цей файл, він доповнюється після кожної лаби.
3. **Двофакторна автентифікація** — увімкнено в **Settings -> Password and authentication**. <!-- TODO: перевірити й дописати спосіб (застосунок / SMS / passkey) -->
4. **GitHub Actions і GitHub Pages**
   - `.github/workflows/main.yml` («My First Workflow») — перший workflow. Запускається на `push`, на `pull_request` у `main` і вручну, виводить повідомлення та інформацію про систему (`uname -a`, `pwd`).
   - `lab1/index.html` — тестова сторінка для GitHub Pages. Pages показує статичний HTML прямо з репозиторію, без власного сервера. <!-- TODO: додати посилання на сайт, якщо його опубліковано -->

---

## Лаб. 2 — Bash-скрипт для підрахунку файлів

Скрипт рахує **звичайні файли** в директорії, а папки й символьні посилання не рахує. `find -maxdepth 1 -type f` знаходить файли тільки в самій директорії, а `wc -l` рахує рядки виводу, тобто кількість файлів.

| Файл | Що робить |
|---|---|
| `lab2/count_files.sh` | базова версія з методички, директорія задана змінною `TARGET_DIR` |
| `lab2/count_files_extended.sh` | окремо рахує файли, директорії й символьні посилання в `/etc` (функція `count_items`) |
| `lab2/count_files_v2.sh` | версія з усіма самостійними завданнями |
| `count_files_v3.sh` (у корені) | та сама логіка, що й у `count_files_v2.sh` |

Версія, яка ще й читає конфіг `/etc/count-files.conf`, лежить у пакетах (`lab4`–`lab6`).

```bash
chmod +x lab2/*.sh
./lab2/count_files.sh
./lab2/count_files_extended.sh
./lab2/count_files_v2.sh [-r] [-e розширення] [директорія]
```

### Самостійні завдання

Усі 4 завдання зроблено в `count_files_v2.sh`. Ця ж логіка далі використовується в пакетах.

| Завдання | Як зроблено |
|---|---|
| 1. Файли з певним розширенням | опція `-e sh` -> `find ... -name "*.sh"`; крапка на початку прибирається, тому `-e .sh` теж працює |
| 2. Директорія як параметр | `TARGET_DIR="${1:-/etc}"` — перший аргумент, а якщо його немає, то `/etc` |
| 3. Рекурсивний підрахунок | опція `-r` прибирає `-maxdepth 1`, і `find` заходить у піддиректорії |
| 4. Загальний розмір | `find -printf '%s\n'` виводить розмір кожного файлу, а `awk` їх додає |

Опції розбирає `getopts`, а аргументи для `find` збираються в масив, тому шляхи з пробілами працюють правильно. Кількість файлів рахується як `find -printf '.' | wc -c` (одна крапка на файл), тому результат правильний, навіть якщо в імені файлу є перенесення рядка.

Результат для директорії `lab2` з `-r` і `-e sh`:

<img src="screenshots/L2_newScriptResult.png" width="290" alt="Результат скрипта лаб. 2">

---

## Лаб. 3 — Завантаження проєкту на GitHub

На GitHub створено репозиторій і підключено його до локального проєкту через SSH. Файли додано в індекс (staging area), закомічено й відправлено в гілку `main`.

```bash
git init
git add README.md lab2/
git commit -m "Initial commit: add count_files script"
git branch -M main
git remote add repos git@github.com:vlaaaaadislave/Lab.git
git push -u repos main
```

`repos` — це назва віддаленого репозиторію (у методичці він називається `origin`). `-u` зв'язує локальну гілку `main` з `repos/main`, тому далі достатньо просто `git push` і `git pull`.

### Самостійні завдання

1. **Зміни й нові коміти** — скрипт змінювався кілька разів (опції, розмір, конфіг), і кожна зміна збережена окремим комітом.
2. **Гілка і злиття** — створено гілку `b1`, у ній зроблено коміт, а потім гілку злито з `main`. Файл `f1.txt` з'явився саме з цієї гілки.
   ```bash
   git switch -c b1
   git add f1.txt && git commit -m "Add f1.txt in branch b1"
   git switch main
   git merge b1
   ```
3. **`git diff` і `git show`**
   - `git diff` — зміни, які ще не додані в індекс;
   - `git diff --staged` — зміни, які підуть у наступний коміт;
   - `git diff main b1` — різниця між двома гілками;
   - `git show <коміт>` — автор, дата, повідомлення й зміни одного коміту;
   - `git show HEAD:lab2/count_files.sh` — файл у тому вигляді, який він мав у вказаному коміті.
4. **Автоматична перевірка синтаксису** — workflow `.github/workflows/syntax-check.yml`:
   - запускається на кожний `push` і `pull_request`, а також вручну;
   - бере список усіх `.sh` у репозиторії через `git ls-files '*.sh'`;
   - `bash -n` перевіряє синтаксис кожного скрипта, не запускаючи його. Перевіряються всі файли, і якщо хоч в одному є помилка, запуск стає червоним;
   - `shellcheck -S error` знаходить помилки, які `bash -n` пропускає. Наприклад, у `lab2/count_files_v2.sh` і `count_files_v3.sh` першим був порожній рядок, а `#!/bin/bash` стояв на другому (помилка SC1128). Цей рядок видалено.

   Щоб перевірити, що workflow справді ловить помилки, у репозиторій додано навмисно зламаний скрипт `count_files_v3_destroyed.sh` (без `do`, `fi` і закривних дужок). На ньому крок `bash -n` падає з помилкою `syntax error near unexpected token`. <!-- TODO: додати скріншот запуску Syntax Check з вкладки Actions -->

---

## Лаб. 4 — RPM-пакет

Скрипт запаковано в RPM-пакет `count-files` для Fedora / RHEL. Після встановлення він працює як команда `count_files` з будь-якої директорії. Пакет зібрано в **Fedora 45 у WSL** за допомогою `rpmbuild`.

| Файл | Призначення |
|---|---|
| `lab4/count-files.spec` | spec-файл: опис пакета, залежності, встановлення файлів, скрипти, історія змін |
| `lab4/count-files-2.0/count_files_v3.sh` | скрипт, встановлюється як `/usr/bin/count_files` |
| `lab4/count-files-2.0/count-files.conf` | конфіг, встановлюється як `/etc/count-files.conf` |
| `lab4/count-files-2.0/count_files.1` | man-сторінка, встановлюється як `/usr/share/man/man1/count_files.1.gz` |
| `lab4/packages/` | зібрані `.rpm` і `.src.rpm` |

### Збірка

```bash
sudo dnf install rpm-build rpmdevtools
rpmdev-setuptree                                   # створює ~/rpmbuild/{SOURCES,SPECS,RPMS,...}
cp -r lab4/count-files-2.0 ~/rpmbuild/SOURCES/
cd ~/rpmbuild/SOURCES && tar czvf count-files-2.0.tar.gz count-files-2.0
cp lab4/count-files.spec ~/rpmbuild/SPECS/
rpmbuild -ba ~/rpmbuild/SPECS/count-files.spec     # -> RPMS/noarch/ і SRPMS/
```

`BuildArch: noarch` означає, що в пакеті тільки скрипт, тому він не залежить від архітектури процесора. `%autosetup` розпаковує архів із джерелами, а `%install` кладе файли в `%{buildroot}`, з якого й збирається пакет.

### Перевірка, встановлення й видалення

```bash
rpm -qip count-files-2.0-1.fc45.noarch.rpm        # інформація про пакет
rpm -qlp count-files-2.0-1.fc45.noarch.rpm        # файли в пакеті
rpm -qp --scripts count-files-2.0-1.fc45.noarch.rpm
sudo rpm -ivh --nosignature count-files-2.0-1.fc45.noarch.rpm
count_files
sudo rpm -e count-files
```

`--nosignature` потрібен, бо пакет не підписаний GPG-ключем, а нові версії `rpm` за замовчуванням перевіряють підпис.

Інформація про пакет (`rpm -qip`):

<img src="screenshots/L5_metaData.png" width="900" alt="Вивід rpm -qip">

### Самостійні завдання

1. **Man-сторінка** — `count_files.1` написана у форматі groff (розділи NAME, SYNOPSIS, DESCRIPTION, OPTIONS, EXAMPLES). Під час збірки `rpmbuild` сам стискає її в `.gz`, тому в `%files` записано `count_files.1*`. Після встановлення працює `man count_files`.
2. **Конфігураційний файл** — `/etc/count-files.conf` задає `TARGET_DIR`, тобто директорію за замовчуванням. Директорія вибирається так: аргумент командного рядка -> `TARGET_DIR` з конфігу -> `/etc`. У spec файл позначено `%config(noreplace)`, тому оновлення не затирає змінений користувачем конфіг (нова версія зберігається як `.rpmnew`).
3. **`%pre` і `%post`** — `%pre` виконується перед встановленням файлів, `%post` — після. Обидва виводять повідомлення, тож видно, коли саме вони спрацьовують. Переглянути їх можна через `rpm -qp --scripts`.
4. **Версія 2.0** — пакет містить скрипт з `-r`, `-e`, директорією в аргументі й загальним розміром, а також конфіг і man-сторінку. Оновлення з 1.0 до 2.0 робиться через `rpm -Uvh`. `rpm -ivh` видає конфлікт, бо `-i` тільки встановлює і не замінює вже встановлену версію.

### Примітки

- У пакеті перший рядок скрипта — `#!/usr/bin/bash`, а не `#!/bin/bash`. Fedora змінює shebang автоматично під час збірки (`brp-mangle-shebangs`).
- Файли з `/mnt/c` мають права `rwxrwxrwx`, бо диск Windows не зберігає права Linux. `install -m 755` і `install -m 644` у `%install` все одно ставлять у пакеті правильні права.

---

## Лаб. 5 — DEB-пакет

Та сама утиліта запакована в DEB-пакет для Debian, Ubuntu і Linux Mint. Пакет зібрано в **Ubuntu у WSL** за допомогою `dpkg-buildpackage` і debhelper, а потім опубліковано в особистому архіві пакетів (PPA) на Launchpad.

| Файл | Призначення |
|---|---|
| `debian/control` | опис пакета й залежності (`Depends: bash, coreutils, findutils`) |
| `debian/changelog` | історія змін; з неї береться версія пакета |
| `debian/rules` | правила збірки: `dh $@` і встановлення скрипта |
| `debian/install` | встановлює `count-files.conf` в `/etc` |
| `debian/postinst`, `debian/prerm` | скрипти, що виконуються після встановлення і перед видаленням |
| `debian/copyright`, `debian/source/format` | ліцензія і формат джерел |
| `count_files.sh`, `count-files.conf` | скрипт і конфіг |

Усі файли лежать у `lab5/count-files-1.0/`, а зібрані пакети — у `lab5/packages/`.

### Збірка

```bash
sudo apt install build-essential debhelper devscripts dh-make
cd ~/deb-build/count-files-1.0
dh_make --native --single --email vladnasinnuk@gmail.com -y   # шаблон директорії debian/
dpkg-buildpackage -us -uc -b                                  # -> ../count-files_1.0-1_all.deb
```

`-us -uc` означає «не підписувати пакет», а `-b` — «зібрати тільки бінарний пакет». `Architecture: all` — це аналог `noarch` з RPM.

### Перевірка, встановлення й видалення

```bash
dpkg -I count-files_1.0-1ubuntu1_all.deb      # інформація про пакет
dpkg -c count-files_1.0-1ubuntu1_all.deb      # файли в пакеті
sudo dpkg -i count-files_1.0-1ubuntu1_all.deb
count_files
sudo apt remove count-files
```

`dpkg -I` показує службові файли пакета (`conffiles`, `control`, `md5sums`, а також скрипти `postinst` і `prerm`, позначені `*`) і поля з `debian/control`:

<img src="screenshots/L4_metaData.png" width="900" alt="Вивід dpkg-deb -I">

Встановлена команда з директорією в аргументі, з `-r` і з `-e txt`:

<img src="screenshots/L5_ScriptFromPackageResult.png" width="776" alt="count_files з DEB-пакета">

### Самостійні завдання

1. **Конфігураційний файл** — `count-files.conf` встановлюється в `/etc/count-files.conf` через `debian/install`. Усі файли в `/etc` debhelper автоматично позначає як conffiles, тому зміни користувача зберігаються після оновлення. `apt remove` видаляє програму, але лишає конфіг, а `apt purge` видаляє і його.
2. **`postinst` і `prerm`** — `postinst` виконується після встановлення й підказує, як запустити програму, а `prerm` виконується перед видаленням і виводить повідомлення. В обох є `set -e`, тож будь-яка помилка зупиняє скрипт.
3. **PPA на Launchpad** — пакет опубліковано в `ppa:vlaaaaaaaaaadd/count-files`. PPA приймає тільки **підписаний пакет з джерелами**, а `.deb` Launchpad збирає на своїх серверах сам:
   1. створено акаунт на Launchpad, згенеровано GPG-ключ, завантажено його на `keyserver.ubuntu.com` і підтверджено в Launchpad;
   2. у changelog додано версію `1.0-1ubuntu1` для Ubuntu `resolute` (26.04), бо Launchpad приймає тільки назви версій Ubuntu, а не `unstable`;
   3. підписаний пакет з джерелами зібрано через `dpkg-buildpackage -S -sa` і завантажено командою `dput ppa:vlaaaaaaaaaadd/count-files ../count-files_1.0-1ubuntu1_source.changes`;
   4. Launchpad зібрав пакет, і він з'явився в списку опублікованих.

   Встановлення з PPA:
   ```bash
   sudo add-apt-repository ppa:vlaaaaaaaaaadd/count-files
   sudo apt update
   sudo apt install count-files
   apt policy count-files          # джерелом буде ppa.launchpadcontent.net
   ```
   <img src="screenshots/L5_publishedPackage.png" width="900" alt="count-files у PPA на Launchpad">

4. **Порівняння RPM і DEB** — у таблиці нижче.

### RPM і DEB

| | RPM (лаб. 4) | DEB (лаб. 5) |
|---|---|---|
| Дистрибутиви | Fedora, RHEL, AlmaLinux | Debian, Ubuntu, Linux Mint |
| Опис пакета | один файл `.spec` | директорія `debian/` з кількома файлами |
| Залежності | `Requires`, `BuildRequires` | `Depends`, `Build-Depends` |
| Інструкції збірки | `%prep`, `%build`, `%install` | `debian/rules` (Makefile + debhelper) |
| Список файлів | вказується вручну в `%files` | збирається автоматично з `debian/<пакет>/` |
| Історія змін | `%changelog` у spec | `debian/changelog` (суворий формат) |
| Конфіги | позначаються `%config(noreplace)` | файли в `/etc` стають conffiles автоматично |
| Скрипти встановлення | `%pre`, `%post`, `%preun`, `%postun` | `preinst`, `postinst`, `prerm`, `postrm` |
| Інструмент збірки | `rpmbuild -ba` | `dpkg-buildpackage` |
| Низький / високий рівень | `rpm` / `dnf` | `dpkg` / `apt` |
| Незалежність від архітектури | `BuildArch: noarch` | `Architecture: all` |
| Особистий репозиторій | COPR (Fedora) | PPA (Launchpad) |

- У RPM усе в одному файлі, тому невеликий пакет описати швидше, але кожен встановлений файл треба вказати в `%files`.
- У DEB опис розбитий на кілька файлів, зате debhelper багато робить сам: список файлів, conffiles, документацію.
- DEB суворіший до формату: дата й два пробіли в `debian/changelog`, табуляція в `debian/rules`, пробіл на початку рядків опису в `debian/control`.

### Відмінності від методички

1. **`debian/install` використовується тільки для конфігу.** Другий параметр у ньому — це директорія, а не нове ім'я файлу. Рядок `count_files.sh usr/bin/count_files` з методички створював директорію `/usr/bin/count_files/`, і збірка падала з помилкою `File exists`. Тому скрипт встановлюється тільки через `debian/rules`, а в `debian/install` записано `count-files.conf etc/`.
2. **Пакет збирається в домашній директорії Linux, а не на диску Windows.** На `/mnt/c` усі файли виконувані, тому debhelper намагався запустити `debian/install` як програму, і збірка падала.
3. **Дата в `debian/changelog`** записана у форматі `date -R` (`+0200`, а не `GMT`), інакше debhelper видає помилку `badly formatted trailer line`.
4. **Зайві шаблонні файли від `dh_make`** (`*.ex`, `README.*`, `*.docs`) видалено, бо частина з них потрапляла в пакет.
5. **Для PPA** формат джерел змінено на `3.0 (quilt)`, версію — на `1.0-1ubuntu1`, а дистрибутив — на `resolute`.

---

## Лаб. 6 — GitHub Actions для збірки пакетів

Workflow `.github/workflows/build-packages.yml` автоматично збирає RPM- і DEB-пакети після кожного `push` і `pull_request` у `main`, а також за кнопкою на вкладці **Actions**. Спочатку перевіряється скрипт, потім збираються пакети, і вони зберігаються як **артефакти** запуску. Коли на GitHub відправляється тег `v*`, пакети ще й публікуються в **релізі**.

| Файл | Призначення |
|---|---|
| `.github/workflows/build-packages.yml` | сам workflow |
| `lab6/count_files.sh` | скрипт (той самий, що в лаб. 4 і 5), з нього збираються обидва пакети |
| `lab6/count-files.conf` | конфіг `/etc/count-files.conf` |
| `lab6/count_files.1` | man-сторінка (тільки в RPM, як у лаб. 4) |
| `lab6/packaging/rpm/count-files.spec` | spec-файл з лаб. 4 |
| `lab6/packaging/deb/debian/` | директорія `debian/` з лаб. 5 |
| `lab6/tests/test_count_files.sh` | тести скрипта |

### Як влаштований workflow

| Поняття | Що це в цьому workflow |
|---|---|
| Workflow | файл `build-packages.yml` — увесь автоматичний процес |
| Event (подія) | що запускає workflow: `push`, `pull_request`, `workflow_dispatch` (ручний запуск), тег `v*` |
| Job | окрема задача: `test`, `build-rpm`, `build-deb`, `release` |
| Step (крок) | одна дія всередині job, наприклад `Build RPM` |
| Action | готовий компонент: `actions/checkout`, `actions/upload-artifact`, `actions/download-artifact`, `actions/cache` |
| Runner | віртуальна машина `ubuntu-latest`, на якій виконується job; збірки йдуть усередині Docker-контейнера потрібного дистрибутива |
| Artifact | файли, які лишаються після запуску, тут — зібрані пакети |

`needs:` задає порядок. `build-rpm` і `build-deb` мають `needs: test`, тому починаються тільки після успішних тестів і йдуть паралельно. `release` чекає на обидві збірки. Кожен job стартує на чистій машині, тому спочатку робить `actions/checkout` (завантажує код репозиторію) і сам встановлює потрібні інструменти.

Що робить кожен job:

- **test** — встановлює ShellCheck, перевіряє скрипт через `bash -n` і `shellcheck -S error` та запускає тести.
- **build-rpm** (контейнер `fedora:44` або `fedora:45`) — ті самі кроки, що в лаб. 4: встановлює `rpm-build` і `rpmdevtools`, пакує скрипт, конфіг і man-сторінку в `count-files-2.0.tar.gz`, копіює spec і запускає `rpmbuild -ba`.
- **build-deb** (контейнер `debian:13`, `ubuntu:24.04` або `ubuntu:26.04`) — ті самі кроки, що в лаб. 5: встановлює `build-essential` і `debhelper`, складає скрипт, конфіг і `debian/` у `build/count-files-1.0/` і запускає `dpkg-buildpackage -us -uc -b`.
- **release** — тільки для тегів `v*`: завантажує всі пакети й створює реліз.

Після збірки кожен job встановлює свій пакет і запускає `count_files /etc`, тож якщо пакет зламаний, запуск стане червоним. Потім пакети копіюються в `artifacts/` і завантажуються на GitHub. Через `if-no-files-found: error` запуск падає, якщо пакет не з'явився. До назви `.deb` додається дистрибутив (наприклад, `debian-13-count-files_1.0-1ubuntu1_all.deb`), бо інакше всі три файли мали б однакову назву.

### Як запустити й перевірити

- **Автоматично** — після `git push` у `main`: **Actions -> Build Packages**.
- **Вручну** — **Actions -> Build Packages -> Run workflow** (працює завдяки `workflow_dispatch`).
- **Пакети** — внизу сторінки запуску, у розділі **Artifacts**: 5 zip-архівів (2 RPM і 3 DEB).
- **Чи працює пакет** — у будь-якому job збірки крок **Install and run the package** показує вивід `count_files /etc`.

Запуск для тегу `v1.0`: усі jobs зелені, включно з `release`, і 5 артефактів:

<img src="screenshots/L6_build.png" width="900" alt="Успішний запуск Build Packages">

### Самостійні завдання

1. **Job для тестування** — job `test`. Тестовий скрипт створює тимчасову директорію з відомими файлами (два `.txt` і один `.sh`, ще один `.txt` у піддиректорії, символьне посилання та порожня директорія з пробілом у назві) і перевіряє 12 випадків: кількість файлів, загальний розмір, `-r`, `-e txt`, `-e .txt`, директорію з пробілом, а також помилки для неіснуючої директорії, невідомої опції та `-e` без значення. Якщо хоч один тест не пройде, пакети не збираються. Локально тести запускаються командою `bash lab6/tests/test_count_files.sh`.

2. **Релізи** — workflow запускається й для тегів `v*`, і тоді виконується job `release` (`if: startsWith(github.ref, 'refs/tags/v')`). Він завантажує всі артефакти й створює реліз командою `gh release create`. Дозвіл `contents: write` дано тільки цьому job, а токен `GITHUB_TOKEN` GitHub створює сам для кожного запуску, тож жодних секретів не потрібно.
   ```bash
   git tag v1.0
   git push repos v1.0       # звичайний git push теги не відправляє
   ```
   Тег — це версія релізу на GitHub, а версії самих пакетів беруться з spec і `debian/changelog` (RPM `2.0-1`, DEB `1.0-1ubuntu1`). У релізі `count-files v1.0` є 2 RPM (Fedora 44 і 45) і 3 DEB, а архіви `Source code` GitHub додає сам:

   <img src="screenshots/L6_release.png" width="900" alt="Реліз count-files v1.0">

3. **Матриця збірки** — `strategy.matrix` запускає окремий job для кожного значення: `build-rpm` для Fedora 44 і 45, `build-deb` для Debian 13, Ubuntu 24.04 і 26.04, тобто 5 збірок паралельно. Значення з матриці підставляється в `container:`, тому збірка йде всередині саме цього дистрибутива. `fail-fast: false` дозволяє іншим збіркам завершитися, навіть якщо одна впала. RPM-файли відрізняються суфіксом дистрибутива (`.fc44`, `.fc45`), а до DEB-файлів додається назва дистрибутива.

4. **Кешування** — `actions/cache` наприкінці job зберігає завантажені `.deb`-залежності (`/var/cache/apt/archives/*.deb`), а в наступному запуску відновлює їх, тож `apt-get` не завантажує їх знову. Образи Debian/Ubuntu після встановлення видаляють завантажені пакети (налаштування `/etc/apt/apt.conf.d/docker-clean`), тому цей файл спочатку прибирається. Ключ кешу складається з назви дистрибутива та хешу `debian/control`, де перелічені залежності для збірки. Якщо вони зміняться, створиться новий кеш.
   - У першому запуску крок **Cache apt packages** пише `Cache not found`, а в наступних — `Cache restored from key: apt-...`.
   - Список кешів: **Actions -> Caches**. Їх три, по одному на дистрибутив, кожен приблизно 110–120 МБ, бо `build-essential` тягне за собою компілятор та інші пакети.
   - Збірки RPM кешу не мають, вони щоразу встановлюють інструменти через `dnf`.

   <img src="screenshots/L6_cahes.png" width="900" alt="Кеші apt у GitHub Actions">

### Відмінності від методички

1. **Файли лежать у `lab6/`**, бо в репозиторії для кожної лаби своя папка. Сам workflow лежить у `.github/workflows/` у корені, бо GitHub шукає workflow тільки там.
2. **RPM збирається з трьох файлів, а не з одного.** Spec версії 2.0 з лаб. 4 встановлює скрипт, конфіг і man-сторінку, тому всі три пакуються в `count-files-2.0.tar.gz`. У spec `count_files_v3.sh` замінено на `count_files.sh`, щоб обидва пакети збиралися з одного файлу.
3. **У Fedora інструменти встановлюються до `checkout`.** Разом з ними ставляться `git` і `tar`, бо в мінімальному образі Fedora їх може не бути, а `checkout` і пакування джерел ними користуються.
4. **DEB збирається в контейнері** (щоб працювала матриця) від імені `root`, тому `sudo` не потрібен. `devscripts` не встановлюється: `dpkg-buildpackage` уже є в `build-essential`.
5. **`chmod +x debian/rules`** — Git на Windows не зберігає права на виконання, а `debian/rules` має бути виконуваним.

---

## Лаб. 7 — Docker-середовище для Jenkins

Jenkins запускається в Docker, і все описано в `lab7/docker-compose.yml`. Контейнери ділять роботу так:

- **jenkins-master** — «начальник»: веб-інтерфейс, задачі, черга збірок;
- **3 агенти** — «робітники», які виконують збірки, у кожного свої інструменти;
- **nginx** — вхід у Jenkins через HTTPS;
- **jenkins-backup** — резервні копії.

```
lab7/
├── jenkins/
│   ├── master/Dockerfile         Jenkins, Docker CLI і плагіни (git, pipeline, docker, Blue Ocean)
│   ├── agent/Dockerfile          агент agent-1 для збірки (build-essential, rpm)
│   ├── agent-python/Dockerfile   агент з Python (самостійне 1)
│   └── agent-node/Dockerfile     агент з Node.js (самостійне 1)
├── nginx/
│   ├── nginx.conf                HTTPS-вхід у Jenkins (самостійне 4)
│   └── certs/jenkins.crt         сертифікат (ключ jenkins.key у git не потрапляє)
├── backup.sh                     резервне копіювання (самостійне 3)
├── docker-compose.yml            усі контейнери разом
└── .gitignore
```

Як це працює:

```
Браузер ──https://localhost──> nginx ──http──> jenkins-master <──порт 50000── агенти
```

- Усі контейнери в одній мережі `jenkins-net`, тому знаходять один одного за іменами (`jenkins-master`).
- Назовні відкритий тільки nginx (порт `443`). Jenkins (`8080`) і порт для агентів (`50000`) доступні лише всередині мережі.
- Агент сам підключається до Master через порт `50000` зі своїм ім'ям і **секретом**, який Jenkins видає під час створення вузла. Після цього Master передає йому задачі.
- `/var/run/docker.sock` дає Jenkins доступ до Docker. Це знадобиться в лаб. 8 для етапів `agent { docker { ... } }`.

### Запуск

1. Встановити **Docker Desktop** з варіантом **WSL 2**. Потім у ньому відкрити **Settings -> Resources -> WSL Integration**, увімкнути **Ubuntu** і натиснути **Apply & restart**. Перевірка в терміналі Ubuntu:
   ```bash
   docker run --rm hello-world
   ```
2. Відкрити термінал Ubuntu (WSL) і перейти в папку `lab7`:
   ```bash
   cd "/mnt/c/Users/vladn/OneDrive/Рабочий стол/5 семестр/OS/testFolderForGitTests/lab7"
   ```
   Під час роботи тут з'являються `jenkins_home/`, `backups/` і `.env`, але в git вони не потрапляють (`.gitignore`).
   Якщо в `nginx/certs` немає `jenkins.key` (наприклад, після `git clone`), треба створити сертифікат заново:
   ```bash
   openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=localhost" \
       -addext "subjectAltName=DNS:localhost" \
       -keyout nginx/certs/jenkins.key -out nginx/certs/jenkins.crt
   ```
3. Зібрати образи й запустити Master, nginx і резервне копіювання. Перша збірка триває кілька хвилин.
   ```bash
   docker compose build
   docker compose up -d jenkins-master nginx jenkins-backup
   docker compose logs -f jenkins-master   # чекаємо "Jenkins is fully up and running", потім Ctrl+C
   ```
4. Відкрити **https://localhost**. Браузер попередить про самопідписаний сертифікат, тож треба натиснути «Додатково» -> «Перейти». Початковий пароль показує команда:
   ```bash
   docker exec jenkins-master cat /var/jenkins_home/secrets/initialAdminPassword
   ```
   Далі **Install suggested plugins** і створення адміністратора. Jenkins URL лишається `https://localhost/`.
5. Створити 3 вузли: **Manage Jenkins -> Nodes -> New Node**, тип **Permanent Agent**.

   | Name | Labels |
   |---|---|
   | `agent-1` | `rpm` |
   | `agent-python` | `python` |
   | `agent-node` | `nodejs` |

   Для кожного вузла:
   - Remote root directory: `/home/jenkins/agent`;
   - Launch method: **Launch agent by connecting it to the controller**.

   Після збереження Jenkins покаже на сторінці вузла команду для запуску агента. Секрет — це довгий рядок з літер і цифр у цій команді. Три секрети треба вписати у файл `.env` (`nano .env`):
   ```
   AGENT_SECRET=секрет_agent-1
   PYTHON_AGENT_SECRET=секрет_agent-python
   NODE_AGENT_SECRET=секрет_agent-node
   ```
   Потім запустити агентів:
   ```bash
   docker compose up -d
   ```

### Перевірка

```bash
docker compose ps                                     # 6 контейнерів працюють
docker exec jenkins-master docker ps                  # Jenkins має доступ до Docker
docker exec jenkins-agent rpmbuild --version          # інструменти agent-1
docker exec jenkins-agent-python python3 --version    # інструменти agent-python
docker exec jenkins-agent-node node --version         # інструменти agent-node
curl -k -I https://localhost/login                    # HTTPS працює, код 200
```

Результат збірки образів і `docker compose ps`:
- усі 4 образи зібрані (перша збірка тривала близько 6 хвилин);
- Master, nginx і три агенти працюють (`Up`);
- у `jenkins-master` порти `8080/tcp, 50000/tcp` без `0.0.0.0`, тобто вони доступні тільки всередині Docker-мережі;
- nginx відкриває назовні лише `0.0.0.0:443->443/tcp`.

`jenkins-backup` запущено пізніше окремою командою `docker compose up -d jenkins-backup`, тому на цьому знімку його ще немає.

<img src="screenshots/L7_compose_ps.png" width="900" alt="Збірка образів і docker compose ps">

На сторінці **Manage Jenkins -> Nodes** усі три агенти онлайн: Jenkins показує для них архітектуру, вільне місце й час відповіді. Якби агент не підключився, біля нього стояв би червоний хрестик, а в колонках — `N/A`.

<img src="screenshots/L7_nodes.png" width="900" alt="Три агенти онлайн на сторінці Nodes">

Щоб перевірити, що агенти справді виконують задачі, створено три задачі **New Item -> Freestyle project**:
- у полі **Restrict where this project can be run** кожної задачі вказано мітку агента;
- у кроці **Execute shell** — команди, які виводять ім'я контейнера (`hostname`), користувача (`whoami`) і версії інструментів.

| Задача | Мітка (агент) | Що вивела |
|---|---|---|
| `Test-Jenkins-Agents` | `rpm` (`agent-1`) | Java 21, RPM 4.20.1 |
| `Test-Python-Agent` | `python` (`agent-python`) | Python 3.13.5, pip 25.1.1 |
| `Test-Node-Agent` | `nodejs` (`agent-node`) | Node.js v20.19.2, npm 9.2.0 |

Усі три задачі завершились успішно, на знімку `Test-Node-Agent` ще має стару назву `nodejs`. Ліворуч у «Статус виконавців побудов» видно всі вузли: у кожного по 2 виконавці, і зараз вони вільні (`0/2`).

<img src="screenshots/L7_jobs.png" width="900" alt="Три тестові задачі завершились успішно">

Console Output задачі `Test-Jenkins-Agents`:
- рядок `Building remotely on agent-1 (rpm)` показує, що задача виконувалась на агенті, а не на Master;
- `hostname` — це ID контейнера `jenkins-agent`, `whoami` — користувач `jenkins`;
- `rpm --version` показує, що інструменти з `jenkins/agent/Dockerfile` встановлені.

<img src="screenshots/L7_agent_console.png" width="900" alt="Console Output задачі на agent-1">

### Самостійні завдання

1. **Додаткові агенти** — крім `agent-1` з інструментами збірки (`build-essential`, `rpm`) є `agent-python` (`python3`, `pip`) і `agent-node` (`nodejs`, `npm`). У кожного вузла своя мітка (`rpm`, `python`, `nodejs`). У задачі мітку вказують у **Restrict where this project can be run**, а в pipeline так: `agent { label 'python' }`. Так не треба ставити всі інструменти в один великий образ. Перевірено трьома тестовими задачами (див. «Перевірка»).
2. **Дані на хості** — замість іменованого тому з методички використано папку `./jenkins_home` на хості. Налаштування, задачі й історія збірок лежать там звичайними файлами й нікуди не зникають після `docker compose down`. Перевірка: після `docker compose down` і `docker compose up -d` Jenkins не просить налаштовувати себе заново.
3. **Резервне копіювання** — контейнер `jenkins-backup` запускає `backup.sh`. Одразу після старту, а далі раз на добу, скрипт пакує `jenkins_home` (без `workspace` і `plugins`) в архів `backups/jenkins_home-<дата>.tar.gz` і лишає 7 найновіших архівів. Перевірка: `ls backups` і `docker compose logs jenkins-backup`. Перший архів — `jenkins_home-2026-12-19_15-43.tar.gz`, близько 52 МБ. Час у назві вказано за UTC, тобто на 2 години менше, ніж за київським часом. Архів робиться «на ходу», поки Jenkins працює, тож файл, який Jenkins саме записує, може потрапити в архів недописаним. Для навчального стенда цього достатньо, а для надійної копії Jenkins на час архівації зупиняють або ставлять спеціальний плагін для бекапів.

   Відновлення з архіву:
   ```bash
   docker compose stop jenkins-master
   tar -xzf backups/jenkins_home-<дата>.tar.gz -C jenkins_home
   docker compose start jenkins-master
   ```
4. **SSL** — HTTPS приймає **nginx**. Він розшифровує запит і передає його в Jenkins звичайним HTTP усередині мережі `jenkins-net`, тож сам Jenkins про SSL нічого не знає. У `nginx.conf` вказано сертифікат, ключ і адресу `http://jenkins-master:8080`, а заголовки `X-Forwarded-*` кажуть Jenkins, що користувач відкрив `https://localhost`. Сертифікат самопідписаний, тому браузер попереджає про нього. Для навчання цього достатньо, а на справжньому сервері беруть сертифікат від центру сертифікації, наприклад Let's Encrypt. Порти `8080` і `50000` назовні не відкриті, тому обійти nginx і зайти в Jenkins без шифрування не вийде.

### Відмінності від методички

1. **Docker Desktop і `docker compose` замість `docker.io` і `docker-compose`.** У нових Ubuntu немає старого `docker-compose` (версія 1), а Docker Desktop уже має версію 2, тому команди пишуться через пробіл. Рядок `version: '3.8'` прибрано, бо нова версія його ігнорує й видає попередження.
2. **Прибрано `JAVA_OPTS=-Djenkins.install.runSetupWizard=false`.** Цей параметр вимикає майстер налаштування, і тоді не створюється адміністратор. Це суперечить кроку 6 методички (пароль, плагіни, обліковий запис).
3. **Агентам потрібен секрет** (`JENKINS_SECRET`), без нього Jenkins їх не пустить. Секрет з'являється тільки після створення вузла в Jenkins, тому агенти запускаються останніми, а секрети лежать у `.env`, який не потрапляє в git.
4. **Master працює від `root`** (`user: root`). Інакше користувач `jenkins` у контейнері отримує `permission denied` при зверненні до `/var/run/docker.sock`.
5. **У Dockerfile Master прибрано `apt-transport-https` і `lsb-release`**: apt давно сам працює з https, а `get.docker.com` визначає систему за `/etc/os-release`.
6. **У `jenkins-master` немає `ports`** (у методичці `8080:8080` і `50000:50000`). Jenkins відкривається через nginx на https://localhost, а агенти підключаються до порту `50000` всередині мережі `jenkins-net`, тому відкривати ці порти на Windows не потрібно.

---

## Автор

Vlad Nasinnuk — <vladnasinnuk@gmail.com>
