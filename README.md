# Linux Lab Scripts

Bash scripts, packages and notes for the laboratory works in the course **"System Programming and Operating System Administration"**.

The main project of the course is `count-files` — a Bash utility that counts regular files in a directory. It starts as a simple script in Lab 2, goes to GitHub in Lab 3, and becomes an RPM package (Lab 4) and a DEB package published in a Launchpad PPA (Lab 5).

## Repository structure

```
.
├── .github/workflows/
│   ├── main.yml                  # Lab 1: first GitHub Actions workflow
│   └── syntax-check.yml          # Lab 3: syntax check of the scripts
├── lab1/
│   └── index.html                # Lab 1: test page for GitHub Pages
├── lab2/
│   ├── count_files.sh            # basic script: regular files in /etc
│   ├── count_files_extended.sh   # files, directories and symbolic links
│   └── count_files_v2.sh         # self-study version (-r, -e, directory, size)
├── lab4/
│   ├── count-files.spec          # RPM spec file, version 2.0
│   ├── count-files-2.0/          # sources: script, config, man page
│   ├── count-files-2.0.tar.gz    # Source0 for rpmbuild
│   └── packages/                 # built .rpm and .src.rpm
├── lab5/
│   ├── count-files-1.0/          # sources with the debian/ directory
│   └── packages/                 # built .deb packages
├── screenshots/
└── count_files_v3.sh             # latest version of the script
```

---

## Lab 1 — GitHub account setup

### Description

A GitHub account was created and the profile was filled in. For working with remote repositories without a password, an SSH key was generated and added to GitHub, and Git was configured with the user name and email.

```bash
ssh-keygen -t ed25519 -C "vladnasinnuk@gmail.com"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub          # copied to Settings -> SSH and GPG keys
ssh -T git@github.com              # "Hi ...! You've successfully authenticated"
git config --global user.name  "Vlad Nasinnuk"
git config --global user.email "vladnasinnuk@gmail.com"
```

The private key `~/.ssh/id_ed25519` stays on the computer, and only the public key `.pub` is given to GitHub. GitHub checks that the client owns the matching private key, so the password is not needed for `git push`.

### Self-study tasks

1. **First repository** — this repository.
2. **README.md** — this file. It describes every lab and is updated after each one.
3. **Two-factor authentication** — 2FA was enabled in **Settings -> Password and authentication**. <!-- TODO: check that this is true and write which method was used (authenticator app / SMS / passkey) -->
4. **GitHub Actions and GitHub Pages**
   - `.github/workflows/main.yml` (*My First Workflow*) is the first workflow. It runs on `push`, on `pull_request` to `main` and manually (`workflow_dispatch`), prints a message and shows information about the runner (`uname -a`, `pwd`).
   - `lab1/index.html` is a test page for GitHub Pages. Pages publishes static HTML from a branch of the repository, without a server of our own. <!-- TODO: add the Pages link if the site was published -->

---

## Lab 2 — Bash script for counting files

### Description

The script counts **regular files** in `/etc`. Directories and symbolic links are not counted. `find` with `-maxdepth 1 -type f` lists the files only in `/etc` itself, and `wc -l` counts the lines of its output.

| File | What it does |
|---|---|
| `lab2/count_files.sh` | basic version from the lab instructions |
| `lab2/count_files_extended.sh` | counts files, directories and symbolic links separately, uses the function `count_items` |
| `lab2/count_files_v2.sh` | version with all self-study tasks |
| `count_files_v3.sh` | latest version, also reads the config file (used in the packages) |

### Usage

```bash
chmod +x lab2/*.sh
./lab2/count_files.sh
./lab2/count_files_extended.sh
./lab2/count_files_v2.sh [-r] [-e extension] [directory]
```

### Self-study tasks

All four tasks are done in `count_files_v2.sh`, and the same logic is used in `count_files_v3.sh` and in the packages.

| Task | Implementation |
|---|---|
| 1. Files with a given extension | option `-e sh` -> `find ... -name "*.sh"`; the leading dot is removed, so `-e .sh` works too |
| 2. Directory as a parameter | `TARGET_DIR="${1:-/etc}"` — the first argument, or `/etc` if it is empty |
| 3. Recursive counting | option `-r` removes `-maxdepth 1` from the `find` arguments |
| 4. Total size | `find -printf '%s\n'` prints the size of every file, `awk` adds them up |

Options are parsed with `getopts`, and the `find` arguments are collected in a Bash array, so paths with spaces work correctly. The number of files is counted with `find -printf '.' | wc -c` — one dot per file — so the result is correct even if a file name contains a line break.

Result of the self-study version for the directory `lab2` with `-r` and `-e sh`:

<img src="screenshots/L2_newScriptResult.png" width="290" alt="Lab 2 script result">

---

## Lab 3 — Uploading the project to GitHub

### Description

A remote repository was created on GitHub and connected to the local project over SSH. The files were added to the staging area, committed and pushed to the `main` branch.

```bash
git init
git add README.md lab2/
git commit -m "Initial commit: add count_files script"
git branch -M main
git remote add origin git@github.com:USERNAME/REPOSITORY.git
git push -u origin main
```

`-u` links the local `main` to `origin/main`, so later a plain `git push` and `git pull` are enough.

### Self-study tasks

1. **Changes and new commits** — the script was changed several times (options, size, config file), and each change was saved with its own commit.
2. **Branch and merge** — the branch `b1` was created, a commit was made in it and the branch was merged into `main`. The file `f1.txt` comes from this branch.
   ```bash
   git switch -c b1
   git add f1.txt && git commit -m "Add f1.txt in branch b1"
   git switch main
   git merge b1
   ```
3. **`git diff` and `git show`**
   - `git diff` — changes in the working directory that are not staged yet;
   - `git diff --staged` — changes that will go into the next commit;
   - `git diff main b1` — difference between two branches;
   - `git show <commit>` — author, date, message and changes of one commit;
   - `git show HEAD:lab2/count_files.sh` — a file as it was in a given commit.
4. **Automatic syntax check** — `.github/workflows/syntax-check.yml` runs on every `push` and `pull_request`. It checks every `.sh` file with `bash -n` (syntax only, the script is not run) and with `shellcheck -S error`, which also finds problems that `bash -n` misses, for example Windows line endings (CRLF) or a shebang that is not on the first line. <!-- TODO: add a screenshot of a successful run from the Actions tab -->

---

## Lab 4 — RPM package

### Description

The script is packed into the RPM package `count-files` for Fedora / RHEL. After installation it works as the command `count_files` from any directory. The package was built in **Fedora 45 in WSL** with `rpmbuild`.

| File | Purpose |
|---|---|
| `lab4/count-files.spec` | spec file: metadata, dependencies, `%install`, `%files`, scriptlets, changelog |
| `lab4/count-files-2.0/count_files_v3.sh` | the script, installed as `/usr/bin/count_files` |
| `lab4/count-files-2.0/count-files.conf` | config file, installed as `/etc/count-files.conf` |
| `lab4/count-files-2.0/count_files.1` | man page, installed as `/usr/share/man/man1/count_files.1.gz` |
| `lab4/packages/count-files-2.0-1.fc45.noarch.rpm` | built package |
| `lab4/packages/count-files-2.0-1.fc45.src.rpm` | source package |

### Build

```bash
sudo dnf install rpm-build rpmdevtools
rpmdev-setuptree                                  # creates ~/rpmbuild/{SOURCES,SPECS,RPMS,...}
cp -r lab4/count-files-2.0 ~/rpmbuild/SOURCES/
cd ~/rpmbuild/SOURCES && tar czvf count-files-2.0.tar.gz count-files-2.0
cp lab4/count-files.spec ~/rpmbuild/SPECS/
rpmbuild -ba ~/rpmbuild/SPECS/count-files.spec    # -> RPMS/noarch/ and SRPMS/
```

`BuildArch: noarch` — the package contains only a script, so it does not depend on the processor architecture. `%autosetup` unpacks `Source0`, and `%install` puts the files into `%{buildroot}`, from which the package is assembled.

### Inspection, installation and removal

```bash
rpm -qip count-files-2.0-1.fc45.noarch.rpm        # package information
rpm -qlp count-files-2.0-1.fc45.noarch.rpm        # files in the package
rpm -qp --scripts count-files-2.0-1.fc45.noarch.rpm
sudo rpm -ivh --nosignature count-files-2.0-1.fc45.noarch.rpm
count_files
sudo rpm -e count-files
```

`--nosignature` is used because the package is not signed with a GPG key, and newer versions of `rpm` check signatures by default. For a package built locally this is acceptable.

Package metadata (`rpm -qip`):

<img src="screenshots/L5_metaData.png" width="900" alt="rpm -qip output">

### Self-study tasks

1. **Man page** — `count_files.1` is written in groff (`.TH`, `.SH NAME`, `SYNOPSIS`, `DESCRIPTION`, `OPTIONS`, `EXAMPLES`, `SEE ALSO`). It is installed to `%{_mandir}/man1/`, and `rpmbuild` compresses it to `.gz` automatically, so `%files` uses `count_files.1*`. After installation `man count_files` shows the help.
2. **Config file** — `/etc/count-files.conf` sets `TARGET_DIR`, the directory that is checked when no argument is given. The directory is chosen in this order: command-line argument -> `TARGET_DIR` from the config -> `/etc`. In the spec the file is marked `%config(noreplace)`: if the user changes it, an upgrade does not overwrite it (the new version is saved as `.rpmnew`), and after removal the changed file is kept as `.rpmsave`.
3. **`%pre` and `%post`** — `%pre` runs before the files are installed, `%post` runs after it. Both print a message, which shows when exactly they run. `rpm -qp --scripts` shows them in the package.
4. **Version 2.0** — the package contains the new script with recursive search (`-r`), filtering by extension (`-e`), a directory argument and the total size, together with the config file and the man page. Upgrading from 1.0 to 2.0 is done with `rpm -Uvh`; `rpm -ivh` fails with a conflict, because `-i` only installs and cannot replace an installed version.

### Notes

- In the package the first line of the script is `#!/usr/bin/bash` instead of `#!/bin/bash`, so the file is 4 bytes bigger than in the archive. Fedora changes shebangs automatically during the build (`brp-mangle-shebangs`), and this is why `/usr/bin/bash` also appears in the dependencies.
- Files from `/mnt/c` have the mode `rwxrwxrwx`, because the Windows disk does not keep Linux permissions. `install -m 755` / `install -m 644` in `%install` set the correct modes in the package anyway.

---

## Lab 5 — DEB package

### Description

The same utility is packed into a DEB package for Debian-based distributions (Debian, Ubuntu, Linux Mint). The package was built in **Ubuntu in WSL** with `dpkg-buildpackage` and debhelper (compat 13), and then published in a personal package archive (PPA) on Launchpad.

| File | Purpose |
|---|---|
| `debian/control` | package metadata and dependencies (`Depends: bash, coreutils, findutils`) |
| `debian/changelog` | version history; the package version is taken from it |
| `debian/rules` | Makefile with build rules: `dh $@` and installation of the script |
| `debian/install` | installs `count-files.conf` to `/etc` |
| `debian/postinst`, `debian/prerm` | maintainer scripts |
| `debian/copyright`, `debian/source/format` | license and source format |
| `count_files.sh`, `count-files.conf` | the script and the config file |

### Build

```bash
sudo apt install build-essential debhelper devscripts dh-make
cd ~/deb-build/count-files-1.0
dh_make --native --single --email vladnasinnuk@gmail.com -y   # template of debian/
dpkg-buildpackage -us -uc -b                                  # -> ../count-files_1.0-1_all.deb
```

`-us -uc` — do not sign the package, `-b` — build only the binary package. `Architecture: all` is the DEB analogue of `noarch`.

### Inspection, installation and removal

```bash
dpkg -I count-files_1.0-1ubuntu1_all.deb      # metadata (control file)
dpkg -c count-files_1.0-1ubuntu1_all.deb      # files in the package
sudo dpkg -i count-files_1.0-1ubuntu1_all.deb
count_files
sudo apt remove count-files
```

`dpkg -I` shows the control part of the package: `conffiles`, `control`, `md5sums` and the executable scripts `postinst` and `prerm` (marked with `*`), and then the package fields:

<img src="screenshots/L4_metaData.png" width="900" alt="dpkg-deb -I output">

The installed command with a directory argument, with `-r` and with `-e txt`:

<img src="screenshots/L5_ScriptFromPackageResult.png" width="776" alt="count_files from the DEB package">

### Self-study tasks

1. **Config file** — `count-files.conf` is installed to `/etc/count-files.conf` by `debian/install`. `dh_installdeb` marks every file in `/etc` as a **conffile** automatically, so changes made by the user are kept on upgrade. `apt remove` removes the program but keeps the config (the package state becomes `rc`), and `apt purge` removes the config too.
2. **`postinst` and `prerm`** — `postinst` runs after installation and prints how to run the program, `prerm` runs before removal and prints a message. Both use `set -e`, so an error stops the script. `dpkg -I` shows both scripts in the control archive of the package.
3. **PPA on Launchpad** — the package is published in `ppa:vlaaaaaaaaaadd/count-files`. A PPA accepts only a **signed source package**, and Launchpad builds the `.deb` on its own servers:
   1. a Launchpad account was created, and a GPG key was generated, uploaded to `keyserver.ubuntu.com` and confirmed in Launchpad;
   2. a new changelog entry `1.0-1ubuntu1` was added for the Ubuntu series `resolute` (26.04) — Launchpad accepts only Ubuntu series names, not `unstable`;
   3. the signed source package was built with `dpkg-buildpackage -S -sa` and uploaded with `dput ppa:vlaaaaaaaaaadd/count-files ../count-files_1.0-1ubuntu1_source.changes`;
   4. Launchpad built the package, and it appeared in the list of published packages.

   Install from the PPA:
   ```bash
   sudo add-apt-repository ppa:vlaaaaaaaaaadd/count-files
   sudo apt update
   sudo apt install count-files
   apt policy count-files          # shows ppa.launchpadcontent.net as the source
   ```
   <img src="screenshots/L5_publishedPackage.png" width="900" alt="count-files in the Launchpad PPA">

4. **RPM vs DEB** — see the table below.

### RPM vs DEB

| | RPM (Lab 4) | DEB (Lab 5) |
|---|---|---|
| Distributions | Fedora, RHEL, AlmaLinux | Debian, Ubuntu, Linux Mint |
| Package description | one `.spec` file | `debian/` directory with several files |
| Metadata | spec header (`Name`, `Version`, `Summary`) | `debian/control` |
| Dependencies | `Requires`, `BuildRequires` | `Depends`, `Build-Depends` |
| Build instructions | `%prep`, `%build`, `%install` | `debian/rules` (Makefile + debhelper) |
| File list | listed explicitly in `%files` | collected automatically from `debian/<package>/` |
| Changelog | `%changelog` in the spec | `debian/changelog` (strict format) |
| Config files | marked with `%config(noreplace)` | files in `/etc` become conffiles automatically |
| Install scripts | `%pre`, `%post`, `%preun`, `%postun` | `preinst`, `postinst`, `prerm`, `postrm` |
| Script argument | number of installed versions (`1` = install, `0` = removal) | action name (`configure`, `remove`, `upgrade`) |
| Build environment | common tree `~/rpmbuild/` | `debian/` inside the project |
| Build tool | `rpmbuild -ba` | `dpkg-buildpackage` |
| Template | `rpmdev-newspec` | `dh_make` |
| Linter | `rpmlint` | `lintian` |
| Low / high level tools | `rpm` / `dnf` | `dpkg` / `apt` |
| Info / contents | `rpm -qip` / `rpm -qlp` | `dpkg -I` / `dpkg -c` |
| Config removal | changed config is kept as `.rpmsave` | `remove` keeps it, `purge` deletes it |
| Arch-independent | `BuildArch: noarch` | `Architecture: all` |
| File name | `count-files-2.0-1.fc45.noarch.rpm` | `count-files_1.0-1_all.deb` |
| Personal repository | COPR (Fedora) | PPA (Launchpad) |

- RPM keeps everything in one file, so a small package is described faster, but every installed file has to be listed in `%files`.
- DEB splits the description into several files, and debhelper does more automatically: the file list, conffiles, documentation and parts of the maintainer scripts.
- DEB is stricter about formatting: the date and the two spaces in `debian/changelog`, tabs in `debian/rules`, leading spaces in the description in `debian/control`.

### Changes compared to the lab instructions

1. **`debian/install` is used only for the config.** Its second field is a target *directory*, not a new file name. The line `count_files.sh usr/bin/count_files` from the instructions creates the directory `/usr/bin/count_files/` and conflicts with the file already installed by `override_dh_auto_install` (`dh_install: error: mkdir debian/count-files/usr/bin/count_files: File exists`). The script is installed only by `debian/rules`, and `debian/install` contains `count-files.conf etc/`.
2. **The package is built in the Linux home directory, not on the Windows disk.** On `/mnt/c` all files are executable and `chmod -x` has no effect. debhelper runs an executable `debian/install` as a program (dh-exec), so the build failed with `Can't exec "/mnt/c/Users/vladn/OneDrive/Рабочий"` — the path contains a space.
3. **Date in `debian/changelog`** is written in the RFC 2822 format (`+0200` instead of `GMT`, as `date -R` prints it), otherwise debhelper reports `badly formatted trailer line`.
4. **Template files from `dh_make`** (`*.ex`, `README.*`, `*.docs`) were removed, because some of them get into the package.
5. **For the PPA** the source format is `3.0 (quilt)`, the version is `1.0-1ubuntu1` and the distribution is `resolute`.

---

## Author

Vlad Nasinnuk — <vladnasinnuk@gmail.com>
