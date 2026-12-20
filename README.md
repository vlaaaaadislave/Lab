# Linux Lab Scripts

Scripts, packages and notes for the lab works of the course **"System Programming and OS Administration"**.

The main project of the course is `count-files`, a Bash utility that counts regular files in a directory. In lab 2 it is a simple script, in lab 3 it goes to GitHub, in labs 4 and 5 it becomes an RPM and a DEB package, in lab 6 both packages are built automatically with GitHub Actions, and in labs 7–8 with Jenkins in Docker.

---

## Lab 1 — GitHub account

A GitHub account was created. To work with the repository without a password, an SSH key was generated and added to GitHub, and the name and email were set in Git.

```bash
ssh-keygen -t ed25519 -C "vladnasinnuk@gmail.com"   # create a key pair
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub        # this key is added in Settings -> SSH and GPG keys
ssh -T git@github.com            # test the connection
git config --global user.name  "Vlad Nasinnuk"
git config --global user.email "vladnasinnuk@gmail.com"
```

The private key `~/.ssh/id_ed25519` stays on the computer, and GitHub gets only the public one (`.pub`). On `git push`, GitHub checks that we have the matching private key, so no password is needed.

### Self-study tasks

1. **First repository** — this repository.
2. **README.md** — this file; it is updated after every lab.
3. **Two-factor authentication** — enabled in **Settings -> Password and authentication**. <!-- TODO: check and add the method (app / SMS / passkey) -->
4. **GitHub Actions and GitHub Pages**
   - `.github/workflows/main.yml` ("My First Workflow") — the first workflow. It runs on `push`, on `pull_request` to `main` and manually, and prints a message and system information (`uname -a`, `pwd`).
   - `lab1/index.html` — a test page for GitHub Pages. Pages serves static HTML straight from the repository, without your own server. <!-- TODO: add a link to the site if it is published -->

---

## Lab 2 — Bash script for counting files

The script counts **regular files** in a directory; folders and symbolic links are not counted. `find -maxdepth 1 -type f` finds files only in the directory itself, and `wc -l` counts the output lines, i.e. the number of files.

| File | What it does |
|---|---|
| `lab2/count_files.sh` | basic version from the lab manual, the directory is set in the `TARGET_DIR` variable |
| `lab2/count_files_extended.sh` | counts files, directories and symbolic links in `/etc` separately (function `count_items`) |
| `lab2/count_files_v2.sh` | version with all self-study tasks |
| `count_files_v3.sh` (in the root) | the same logic as `count_files_v2.sh` |

The version that also reads the config `/etc/count-files.conf` is in the packages (`lab4`–`lab6`).

```bash
chmod +x lab2/*.sh
./lab2/count_files.sh
./lab2/count_files_extended.sh
./lab2/count_files_v2.sh [-r] [-e extension] [directory]
```

### Self-study tasks

All 4 tasks are done in `count_files_v2.sh`. The same logic is used later in the packages.

| Task | How it is done |
|---|---|
| 1. Files with a given extension | option `-e sh` -> `find ... -name "*.sh"`; a leading dot is removed, so `-e .sh` works too |
| 2. Directory as a parameter | `TARGET_DIR="${1:-/etc}"` — the first argument, or `/etc` if there is none |
| 3. Recursive count | option `-r` removes `-maxdepth 1`, and `find` goes into subdirectories |
| 4. Total size | `find -printf '%s\n'` prints the size of each file, and `awk` adds them up |

Options are parsed by `getopts`, and the arguments for `find` are collected in an array, so paths with spaces work correctly. The number of files is counted as `find -printf '.' | wc -c` (one dot per file), so the result is correct even if a file name contains a newline.

Result for the `lab2` directory with `-r` and `-e sh`:

<img src="screenshots/L2_newScriptResult.png" width="290" alt="Lab 2 script result">

---

## Lab 3 — Uploading the project to GitHub

A repository was created on GitHub and connected to the local project over SSH. The files were added to the index (staging area), committed and pushed to the `main` branch.

```bash
git init
git add README.md lab2/
git commit -m "Initial commit: add count_files script"
git branch -M main
git remote add repos git@github.com:vlaaaaadislave/Lab.git
git push -u repos main
```

`repos` is the name of the remote repository (the lab manual calls it `origin`). `-u` links the local `main` branch to `repos/main`, so after that plain `git push` and `git pull` are enough.

### Self-study tasks

1. **Changes and new commits** — the script was changed several times (options, size, config), and each change is saved in a separate commit.
2. **Branch and merge** — branch `b1` was created, a commit was made in it, and then the branch was merged into `main`. The file `f1.txt` came from this branch.
   ```bash
   git switch -c b1
   git add f1.txt && git commit -m "Add f1.txt in branch b1"
   git switch main
   git merge b1
   ```
3. **`git diff` and `git show`**
   - `git diff` — changes not yet added to the index;
   - `git diff --staged` — changes that will go into the next commit;
   - `git diff main b1` — the difference between two branches;
   - `git show <commit>` — author, date, message and changes of one commit;
   - `git show HEAD:lab2/count_files.sh` — the file as it was in the given commit.
4. **Automatic syntax check** — workflow `.github/workflows/syntax-check.yml`:
   - runs on every `push` and `pull_request`, and manually;
   - gets the list of all `.sh` files in the repository with `git ls-files '*.sh'`;
   - `bash -n` checks the syntax of each script without running it. All files are checked, and if even one has an error, the run turns red;
   - `shellcheck -S error` finds errors that `bash -n` misses. For example, in `lab2/count_files_v2.sh` and `count_files_v3.sh` the first line was empty and `#!/bin/bash` was on the second one (error SC1128). That line was removed.

   To check that the workflow really catches errors, a deliberately broken script `count_files_v3_destroyed.sh` was added to the repository (without `do`, `fi` and closing brackets). On it the `bash -n` step fails with `syntax error near unexpected token`. <!-- TODO: add a screenshot of the Syntax Check run from the Actions tab -->

---

## Lab 4 — RPM package

The script is packaged as the RPM package `count-files` for Fedora / RHEL. After installation it works as the `count_files` command from any directory. The package was built in **Fedora 45 in WSL** with `rpmbuild`.

| File | Purpose |
|---|---|
| `lab4/count-files.spec` | spec file: package description, dependencies, file installation, scripts, change history |
| `lab4/count-files-2.0/count_files_v3.sh` | the script, installed as `/usr/bin/count_files` |
| `lab4/count-files-2.0/count-files.conf` | the config, installed as `/etc/count-files.conf` |
| `lab4/count-files-2.0/count_files.1` | the man page, installed as `/usr/share/man/man1/count_files.1.gz` |
| `lab4/packages/` | built `.rpm` and `.src.rpm` |

### Build

```bash
sudo dnf install rpm-build rpmdevtools
rpmdev-setuptree                                   # creates ~/rpmbuild/{SOURCES,SPECS,RPMS,...}
cp -r lab4/count-files-2.0 ~/rpmbuild/SOURCES/
cd ~/rpmbuild/SOURCES && tar czvf count-files-2.0.tar.gz count-files-2.0
cp lab4/count-files.spec ~/rpmbuild/SPECS/
rpmbuild -ba ~/rpmbuild/SPECS/count-files.spec     # -> RPMS/noarch/ and SRPMS/
```

`BuildArch: noarch` means the package contains only a script, so it does not depend on the CPU architecture. `%autosetup` unpacks the source archive, and `%install` puts the files into `%{buildroot}`, from which the package is built.

### Check, install and remove

```bash
rpm -qip count-files-2.0-1.fc45.noarch.rpm        # package information
rpm -qlp count-files-2.0-1.fc45.noarch.rpm        # files in the package
rpm -qp --scripts count-files-2.0-1.fc45.noarch.rpm
sudo rpm -ivh --nosignature count-files-2.0-1.fc45.noarch.rpm
count_files
sudo rpm -e count-files
```

`--nosignature` is needed because the package is not signed with a GPG key, and new versions of `rpm` check the signature by default.

Package information (`rpm -qip`):

<img src="screenshots/L5_metaData.png" width="900" alt="rpm -qip output">

### Self-study tasks

1. **Man page** — `count_files.1` is written in groff format (sections NAME, SYNOPSIS, DESCRIPTION, OPTIONS, EXAMPLES). During the build `rpmbuild` compresses it to `.gz` itself, so `%files` lists `count_files.1*`. After installation `man count_files` works.
2. **Configuration file** — `/etc/count-files.conf` sets `TARGET_DIR`, the default directory. The directory is chosen like this: command-line argument -> `TARGET_DIR` from the config -> `/etc`. In the spec the file is marked `%config(noreplace)`, so an update does not overwrite a config changed by the user (the new version is saved as `.rpmnew`).
3. **`%pre` and `%post`** — `%pre` runs before the files are installed, `%post` after. Both print a message, so you can see when exactly they run. They can be viewed with `rpm -qp --scripts`.
4. **Version 2.0** — the package contains the script with `-r`, `-e`, a directory argument and the total size, plus the config and the man page. Upgrading from 1.0 to 2.0 is done with `rpm -Uvh`. `rpm -ivh` reports a conflict, because `-i` only installs and does not replace an installed version.

### Notes

- In the package the first line of the script is `#!/usr/bin/bash`, not `#!/bin/bash`. Fedora changes the shebang automatically during the build (`brp-mangle-shebangs`).
- Files from `/mnt/c` have `rwxrwxrwx` permissions, because the Windows drive does not store Linux permissions. `install -m 755` and `install -m 644` in `%install` still set the correct permissions in the package.

---

## Lab 5 — DEB package

The same utility is packaged as a DEB package for Debian, Ubuntu and Linux Mint. The package was built in **Ubuntu in WSL** with `dpkg-buildpackage` and debhelper, and then published in a Personal Package Archive (PPA) on Launchpad.

| File | Purpose |
|---|---|
| `debian/control` | package description and dependencies (`Depends: bash, coreutils, findutils`) |
| `debian/changelog` | change history; the package version is taken from it |
| `debian/rules` | build rules: `dh $@` and installing the script |
| `debian/install` | installs `count-files.conf` into `/etc` |
| `debian/postinst`, `debian/prerm` | scripts that run after installation and before removal |
| `debian/copyright`, `debian/source/format` | license and source format |
| `count_files.sh`, `count-files.conf` | the script and the config |

All files are in `lab5/count-files-1.0/`, and the built packages are in `lab5/packages/`.

### Build

```bash
sudo apt install build-essential debhelper devscripts dh-make
cd ~/deb-build/count-files-1.0
dh_make --native --single --email vladnasinnuk@gmail.com -y   # template for the debian/ directory
dpkg-buildpackage -us -uc -b                                  # -> ../count-files_1.0-1_all.deb
```

`-us -uc` means "do not sign the package", and `-b` means "build only the binary package". `Architecture: all` is the equivalent of `noarch` in RPM.

### Check, install and remove

```bash
dpkg -I count-files_1.0-1ubuntu1_all.deb      # package information
dpkg -c count-files_1.0-1ubuntu1_all.deb      # files in the package
sudo dpkg -i count-files_1.0-1ubuntu1_all.deb
count_files
sudo apt remove count-files
```

`dpkg -I` shows the control files of the package (`conffiles`, `control`, `md5sums`, and the `postinst` and `prerm` scripts marked with `*`) and the fields from `debian/control`:

<img src="screenshots/L4_metaData.png" width="900" alt="dpkg-deb -I output">

The installed command with a directory argument, with `-r` and with `-e txt`:

<img src="screenshots/L5_ScriptFromPackageResult.png" width="776" alt="count_files from the DEB package">

### Self-study tasks

1. **Configuration file** — `count-files.conf` is installed to `/etc/count-files.conf` through `debian/install`. debhelper automatically marks all files in `/etc` as conffiles, so the user's changes are kept after an update. `apt remove` removes the program but keeps the config, and `apt purge` removes it too.
2. **`postinst` and `prerm`** — `postinst` runs after installation and tells how to start the program, and `prerm` runs before removal and prints a message. Both have `set -e`, so any error stops the script.
3. **PPA on Launchpad** — the package is published in `ppa:vlaaaaaaaaaadd/count-files`. A PPA accepts only a **signed source package**, and Launchpad builds the `.deb` on its own servers:
   1. a Launchpad account was created, and a GPG key was generated, uploaded to `keyserver.ubuntu.com` and confirmed in Launchpad;
   2. version `1.0-1ubuntu1` for Ubuntu `resolute` (26.04) was added to the changelog, because Launchpad accepts only Ubuntu release names, not `unstable`;
   3. the signed source package was built with `dpkg-buildpackage -S -sa` and uploaded with `dput ppa:vlaaaaaaaaaadd/count-files ../count-files_1.0-1ubuntu1_source.changes`;
   4. Launchpad built the package, and it appeared in the list of published packages.

   Installing from the PPA:
   ```bash
   sudo add-apt-repository ppa:vlaaaaaaaaaadd/count-files
   sudo apt update
   sudo apt install count-files
   apt policy count-files          # the source will be ppa.launchpadcontent.net
   ```
   <img src="screenshots/L5_publishedPackage.png" width="900" alt="count-files in the PPA on Launchpad">

4. **RPM vs DEB comparison** — see the table below.

### RPM vs DEB

| | RPM (lab 4) | DEB (lab 5) |
|---|---|---|
| Distributions | Fedora, RHEL, AlmaLinux | Debian, Ubuntu, Linux Mint |
| Package description | one `.spec` file | `debian/` directory with several files |
| Dependencies | `Requires`, `BuildRequires` | `Depends`, `Build-Depends` |
| Build instructions | `%prep`, `%build`, `%install` | `debian/rules` (Makefile + debhelper) |
| File list | listed manually in `%files` | collected automatically from `debian/<package>/` |
| Change history | `%changelog` in the spec | `debian/changelog` (strict format) |
| Configs | marked with `%config(noreplace)` | files in `/etc` become conffiles automatically |
| Install scripts | `%pre`, `%post`, `%preun`, `%postun` | `preinst`, `postinst`, `prerm`, `postrm` |
| Build tool | `rpmbuild -ba` | `dpkg-buildpackage` |
| Low / high level | `rpm` / `dnf` | `dpkg` / `apt` |
| Architecture independence | `BuildArch: noarch` | `Architecture: all` |
| Personal repository | COPR (Fedora) | PPA (Launchpad) |

- In RPM everything is in one file, so a small package is faster to describe, but every installed file has to be listed in `%files`.
- In DEB the description is split into several files, but debhelper does a lot by itself: the file list, conffiles, documentation.
- DEB is stricter about the format: the date and two spaces in `debian/changelog`, tabs in `debian/rules`, a space at the start of the description lines in `debian/control`.

### Differences from the lab manual

1. **`debian/install` is used only for the config.** Its second field is a directory, not a new file name. The line `count_files.sh usr/bin/count_files` from the manual created the directory `/usr/bin/count_files/`, and the build failed with `File exists`. So the script is installed only through `debian/rules`, and `debian/install` contains `count-files.conf etc/`.
2. **The package is built in the Linux home directory, not on the Windows drive.** On `/mnt/c` all files are executable, so debhelper tried to run `debian/install` as a program, and the build failed.
3. **The date in `debian/changelog`** is in the `date -R` format (`+0200`, not `GMT`), otherwise debhelper reports `badly formatted trailer line`.
4. **Extra template files from `dh_make`** (`*.ex`, `README.*`, `*.docs`) were deleted, because some of them ended up in the package.
5. **For the PPA** the source format was changed to `3.0 (quilt)`, the version to `1.0-1ubuntu1`, and the distribution to `resolute`.

---

## Lab 6 — GitHub Actions for building packages

The workflow `.github/workflows/build-packages.yml` automatically builds the RPM and DEB packages after every `push` and `pull_request` to `main`, and also by a button on the **Actions** tab. First the script is checked, then the packages are built and saved as run **artifacts**. When a `v*` tag is pushed to GitHub, the packages are also published in a **release**.

| File | Purpose |
|---|---|
| `.github/workflows/build-packages.yml` | the workflow itself |
| `lab6/count_files.sh` | the script (the same as in labs 4 and 5); both packages are built from it |
| `lab6/count-files.conf` | the config `/etc/count-files.conf` |
| `lab6/count_files.1` | the man page (only in the RPM, as in lab 4) |
| `lab6/packaging/rpm/count-files.spec` | the spec file from lab 4 |
| `lab6/packaging/deb/debian/` | the `debian/` directory from lab 5 |
| `lab6/tests/test_count_files.sh` | tests for the script |

### How the workflow works

| Concept | What it is in this workflow |
|---|---|
| Workflow | the `build-packages.yml` file — the whole automated process |
| Event | what starts the workflow: `push`, `pull_request`, `workflow_dispatch` (manual run), a `v*` tag |
| Job | a separate task: `test`, `build-rpm`, `build-deb`, `release` |
| Step | one action inside a job, for example `Build RPM` |
| Action | a ready-made component: `actions/checkout`, `actions/upload-artifact`, `actions/download-artifact`, `actions/cache` |
| Runner | the `ubuntu-latest` virtual machine the job runs on; the builds run inside a Docker container of the required distribution |
| Artifact | files kept after the run, here — the built packages |

`needs:` sets the order. `build-rpm` and `build-deb` have `needs: test`, so they start only after the tests pass and run in parallel. `release` waits for both builds. Each job starts on a clean machine, so it first runs `actions/checkout` (downloads the repository code) and installs the tools it needs.

What each job does:

- **test** — installs ShellCheck, checks the script with `bash -n` and `shellcheck -S error` and runs the tests.
- **build-rpm** (container `fedora:44` or `fedora:45`) — the same steps as in lab 4: installs `rpm-build` and `rpmdevtools`, packs the script, the config and the man page into `count-files-2.0.tar.gz`, copies the spec and runs `rpmbuild -ba`.
- **build-deb** (container `debian:13`, `ubuntu:24.04` or `ubuntu:26.04`) — the same steps as in lab 5: installs `build-essential` and `debhelper`, puts the script, the config and `debian/` into `build/count-files-1.0/` and runs `dpkg-buildpackage -us -uc -b`.
- **release** — only for `v*` tags: downloads all packages and creates a release.

After the build each job installs its package and runs `count_files /etc`, so if the package is broken, the run turns red. Then the packages are copied to `artifacts/` and uploaded to GitHub. Because of `if-no-files-found: error`, the run fails if a package did not appear. The distribution name is added to the `.deb` name (for example, `debian-13-count-files_1.0-1ubuntu1_all.deb`), otherwise all three files would have the same name.

### How to run and check

- **Automatically** — after `git push` to `main`: **Actions -> Build Packages**.
- **Manually** — **Actions -> Build Packages -> Run workflow** (works thanks to `workflow_dispatch`).
- **Packages** — at the bottom of the run page, in the **Artifacts** section: 5 zip archives (2 RPM and 3 DEB).
- **Does the package work** — in any build job the **Install and run the package** step shows the output of `count_files /etc`.

Run for the `v1.0` tag: all jobs are green, including `release`, and there are 5 artifacts:

<img src="screenshots/L6_build.png" width="900" alt="Successful Build Packages run">

### Self-study tasks

1. **Testing job** — the `test` job. The test script creates a temporary directory with known files (two `.txt` and one `.sh`, another `.txt` in a subdirectory, a symbolic link and an empty directory with a space in its name) and checks 12 cases: the number of files, the total size, `-r`, `-e txt`, `-e .txt`, a directory with a space, and errors for a non-existent directory, an unknown option and `-e` without a value. If even one test fails, the packages are not built. Locally the tests are run with `bash lab6/tests/test_count_files.sh`.

2. **Releases** — the workflow also runs for `v*` tags, and then the `release` job runs (`if: startsWith(github.ref, 'refs/tags/v')`). It downloads all artifacts and creates a release with `gh release create`. The `contents: write` permission is given only to this job, and GitHub creates the `GITHUB_TOKEN` itself for each run, so no secrets are needed.
   ```bash
   git tag v1.0
   git push repos v1.0       # a plain git push does not send tags
   ```
   The tag is the release version on GitHub, while the package versions come from the spec and `debian/changelog` (RPM `2.0-1`, DEB `1.0-1ubuntu1`). The `count-files v1.0` release has 2 RPMs (Fedora 44 and 45) and 3 DEBs, and GitHub adds the `Source code` archives itself:

   <img src="screenshots/L6_release.png" width="900" alt="count-files v1.0 release">

3. **Build matrix** — `strategy.matrix` runs a separate job for each value: `build-rpm` for Fedora 44 and 45, `build-deb` for Debian 13, Ubuntu 24.04 and 26.04, i.e. 5 builds in parallel. The matrix value is put into `container:`, so the build runs inside exactly that distribution. `fail-fast: false` lets the other builds finish even if one fails. The RPM files differ by the distribution suffix (`.fc44`, `.fc45`), and the distribution name is added to the DEB files.

4. **Caching** — at the end of the job `actions/cache` saves the downloaded `.deb` dependencies (`/var/cache/apt/archives/*.deb`), and in the next run restores them, so `apt-get` does not download them again. Debian/Ubuntu images delete downloaded packages after installation (the setting `/etc/apt/apt.conf.d/docker-clean`), so this file is removed first. The cache key consists of the distribution name and the hash of `debian/control`, which lists the build dependencies. If they change, a new cache is created.
   - In the first run the **Cache apt packages** step says `Cache not found`, and in the following ones `Cache restored from key: apt-...`.
   - The list of caches: **Actions -> Caches**. There are three, one per distribution, each about 110–120 MB, because `build-essential` pulls in the compiler and other packages.
   - The RPM builds have no cache; they install the tools with `dnf` every time.

   <img src="screenshots/L6_cahes.png" width="900" alt="apt caches in GitHub Actions">

### Differences from the lab manual

1. **The files are in `lab6/`**, because each lab has its own folder in the repository. The workflow itself is in `.github/workflows/` in the root, because GitHub looks for workflows only there.
2. **The RPM is built from three files, not one.** The version 2.0 spec from lab 4 installs the script, the config and the man page, so all three are packed into `count-files-2.0.tar.gz`. In the spec `count_files_v3.sh` was replaced with `count_files.sh`, so both packages are built from the same file.
3. **In Fedora the tools are installed before `checkout`.** `git` and `tar` are installed together with them, because the minimal Fedora image may not have them, and `checkout` and source packing use them.
4. **The DEB is built in a container** (so that the matrix works) as `root`, so `sudo` is not needed. `devscripts` is not installed: `dpkg-buildpackage` is already in `build-essential`.
5. **`chmod +x debian/rules`** — Git on Windows does not keep the executable bit, and `debian/rules` must be executable.

---

## Lab 7 — Docker environment for Jenkins

Jenkins runs in Docker, and everything is described in `lab7/docker-compose.yml`. The containers divide the work like this:

- **jenkins-master** — the "boss": web interface, jobs, build queue;
- **3 agents** — the "workers" that run builds, each with its own tools;
- **nginx** — the HTTPS entry to Jenkins;
- **jenkins-backup** — backups.


How it works:

```
Browser ──https://localhost──> nginx ──http──> jenkins-master <──port 50000── agents
```

- All containers are in one network `jenkins-net`, so they find each other by name (`jenkins-master`).
- Only nginx is open to the outside (port `443`). Jenkins (`8080`) and the agent port (`50000`) are available only inside the network.
- An agent connects to the Master itself through port `50000` with its name and a **secret**, which Jenkins issues when the node is created. After that the Master sends it jobs.
- `/var/run/docker.sock` gives Jenkins access to Docker. It is needed in lab 8 for the `agent { docker { ... } }` stages.

### Running

1. Install **Docker Desktop** with the **WSL 2** option. Then open **Settings -> Resources -> WSL Integration** in it, enable **Ubuntu** and click **Apply & restart**. Check in the Ubuntu terminal:
   ```bash
   docker run --rm hello-world
   ```
2. Open the Ubuntu (WSL) terminal and go to the `lab7` folder:
   ```bash
   cd "/mnt/c/Users/vladn/OneDrive/Рабочий стол/5 семестр/OS/testFolderForGitTests/lab7"
   ```
   While it runs, `jenkins_home/`, `backups/` and `.env` appear here, but they do not get into git (`.gitignore`).
   If there is no `jenkins.key` in `nginx/certs` (for example, after `git clone`), the certificate has to be created again:
   ```bash
   openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=localhost" \
       -addext "subjectAltName=DNS:localhost" \
       -keyout nginx/certs/jenkins.key -out nginx/certs/jenkins.crt
   ```
3. Build the images and start the Master, nginx and backups. The first build takes a few minutes.
   ```bash
   docker compose build
   docker compose up -d jenkins-master nginx jenkins-backup
   docker compose logs -f jenkins-master   # wait for "Jenkins is fully up and running", then Ctrl+C
   ```
4. Open **https://localhost**. The browser warns about the self-signed certificate, so click "Advanced" -> "Proceed". The initial password is shown by the command:
   ```bash
   docker exec jenkins-master cat /var/jenkins_home/secrets/initialAdminPassword
   ```
   Then **Install suggested plugins** and create the administrator. The Jenkins URL stays `https://localhost/`.
5. Create 3 nodes: **Manage Jenkins -> Nodes -> New Node**, type **Permanent Agent**.

   | Name | Labels |
   |---|---|
   | `agent-1` | `rpm` |
   | `agent-python` | `python` |
   | `agent-node` | `nodejs` |

   For each node:
   - Remote root directory: `/home/jenkins/agent`;
   - Launch method: **Launch agent by connecting it to the controller**.

   After saving, Jenkins shows the command for starting the agent on the node page. The secret is the long string of letters and digits in this command. The three secrets go into the `.env` file (`nano .env`):
   ```
   AGENT_SECRET=secret_of_agent-1
   PYTHON_AGENT_SECRET=secret_of_agent-python
   NODE_AGENT_SECRET=secret_of_agent-node
   ```
   Then start the agents:
   ```bash
   docker compose up -d
   ```

### Checking

```bash
docker compose ps                                     # 6 containers are running
docker exec jenkins-master docker ps                  # Jenkins has access to Docker
docker exec jenkins-agent rpmbuild --version          # agent-1 tools
docker exec jenkins-agent-python python3 --version    # agent-python tools
docker exec jenkins-agent-node node --version         # agent-node tools
curl -k -I https://localhost/login                    # HTTPS works, code 200
```

Result of building the images and `docker compose ps`:
- all 4 images are built (the first build took about 6 minutes);
- the Master, nginx and three agents are running (`Up`);
- `jenkins-master` has the ports `8080/tcp, 50000/tcp` without `0.0.0.0`, i.e. they are available only inside the Docker network;
- nginx exposes only `0.0.0.0:443->443/tcp`.

`jenkins-backup` was started later with a separate command `docker compose up -d jenkins-backup`, so it is not in this screenshot yet.

<img src="screenshots/L7_compose_ps.png" width="900" alt="Building the images and docker compose ps">

On the **Manage Jenkins -> Nodes** page all three agents are online: Jenkins shows their architecture, free space and response time. If an agent had not connected, there would be a red cross next to it and `N/A` in the columns.

<img src="screenshots/L7_nodes.png" width="900" alt="Three agents online on the Nodes page">

To check that the agents really run jobs, three **New Item -> Freestyle project** jobs were created:
- the **Restrict where this project can be run** field of each job contains the agent label;
- the **Execute shell** step contains commands that print the container name (`hostname`), the user (`whoami`) and the tool versions.

| Job | Label (agent) | What it printed |
|---|---|---|
| `Test-Jenkins-Agents` | `rpm` (`agent-1`) | Java 21, RPM 4.20.1 |
| `Test-Python-Agent` | `python` (`agent-python`) | Python 3.13.5, pip 25.1.1 |
| `Test-Node-Agent` | `nodejs` (`agent-node`) | Node.js v20.19.2, npm 9.2.0 |

All three jobs finished successfully; in the screenshot `Test-Node-Agent` still has its old name `nodejs`. On the left, the "Build Executor Status" panel shows all nodes: each has 2 executors, and they are free now (`0/2`).

<img src="screenshots/L7_jobs.png" width="900" alt="Three test jobs finished successfully">

Console Output of the `Test-Jenkins-Agents` job:
- the line `Building remotely on agent-1 (rpm)` shows that the job ran on the agent, not on the Master;
- `hostname` is the ID of the `jenkins-agent` container, `whoami` is the `jenkins` user;
- `rpm --version` shows that the tools from `jenkins/agent/Dockerfile` are installed.

<img src="screenshots/L7_agent_console.png" width="900" alt="Console Output of a job on agent-1">

### Self-study tasks

1. **Additional agents** — besides `agent-1` with build tools (`build-essential`, `rpm`), there are `agent-python` (`python3`, `pip`) and `agent-node` (`nodejs`, `npm`). Each node has its own label (`rpm`, `python`, `nodejs`). In a job the label goes into **Restrict where this project can be run**, and in a pipeline it looks like this: `agent { label 'python' }`. This way there is no need to put all tools into one big image. Checked with three test jobs (see "Checking").
2. **Data on the host** — instead of the named volume from the manual, the `./jenkins_home` folder on the host is used. Settings, jobs and build history are stored there as regular files and do not disappear after `docker compose down`. Check: after `docker compose down` and `docker compose up -d` Jenkins does not ask to be set up again.
3. **Backups** — the `jenkins-backup` container runs `backup.sh`. Right after the start, and then once a day, the script packs `jenkins_home` (without `workspace` and `plugins`) into the archive `backups/jenkins_home-<date>.tar.gz` and keeps the 7 newest archives. Check: `ls backups` and `docker compose logs jenkins-backup`. The first archive is `jenkins_home-2026-12-19_15-43.tar.gz`, about 52 MB. The time in the name is in UTC, i.e. 2 hours less than Kyiv time. The archive is made "on the fly" while Jenkins is running, so a file that Jenkins is writing at that moment may end up in the archive incomplete. This is enough for a training setup; for a reliable copy Jenkins is stopped during archiving, or a special backup plugin is used.

   Restoring from an archive:
   ```bash
   docker compose stop jenkins-master
   tar -xzf backups/jenkins_home-<date>.tar.gz -C jenkins_home
   docker compose start jenkins-master
   ```
4. **SSL** — HTTPS is handled by **nginx**. It decrypts the request and passes it to Jenkins as plain HTTP inside the `jenkins-net` network, so Jenkins itself knows nothing about SSL. `nginx.conf` sets the certificate, the key and the address `http://jenkins-master:8080`, and the `X-Forwarded-*` headers tell Jenkins that the user opened `https://localhost`. The certificate is self-signed, so the browser warns about it. That is enough for learning; a real server uses a certificate from a certificate authority, for example Let's Encrypt. The ports `8080` and `50000` are not open to the outside, so it is impossible to bypass nginx and open Jenkins without encryption.

### Differences from the lab manual

1. **Docker Desktop and `docker compose` instead of `docker.io` and `docker-compose`.** New Ubuntu releases no longer have the old `docker-compose` (version 1), while Docker Desktop already has version 2, so the commands are written with a space. The line `version: '3.8'` was removed, because the new version ignores it and prints a warning.
2. **`JAVA_OPTS=-Djenkins.install.runSetupWizard=false` was removed.** This parameter disables the setup wizard, and then no administrator is created. That contradicts step 6 of the manual (password, plugins, account).
3. **Agents need a secret** (`JENKINS_SECRET`); without it Jenkins does not let them in. The secret appears only after the node is created in Jenkins, so the agents are started last, and the secrets are kept in `.env`, which does not get into git.
4. **The Master runs as `root`** (`user: root`). Otherwise the `jenkins` user in the container gets `permission denied` when accessing `/var/run/docker.sock`.
5. **`apt-transport-https` and `lsb-release` were removed from the Master Dockerfile**: apt has handled https by itself for a long time, and `get.docker.com` detects the system from `/etc/os-release`.
6. **`jenkins-master` has no `ports`** (the manual has `8080:8080` and `50000:50000`). Jenkins is opened through nginx at https://localhost, and the agents connect to port `50000` inside the `jenkins-net` network, so there is no need to open these ports on Windows.

---

## Lab 8 — Jenkins Pipeline

The pipeline is described in the file `lab8/Jenkinsfile`, which is stored in the repository together with the code. Jenkins from lab 7 takes this file from GitHub and runs the stages one after another: it checks the script, builds the RPM and DEB in parallel, checks that the packages install, and publishes them to a package repository. At the end Jenkins sends an email with the result.

| File | Purpose |
|---|---|
| `lab8/Jenkinsfile` | the pipeline itself |
| `lab8/docker-compose.yml` | two extra containers: the `mailpit` mail server and the `packages-repo` package repository |
| `lab6/count_files.sh`, `lab6/tests/`, `lab6/packaging/` | the script, tests, spec and `debian/` from lab 6; the packages are built from them |

### How the pipeline works

| Concept | What it is in this Jenkinsfile |
|---|---|
| `pipeline` | the root block; everything is described inside it |
| `agent` | where it runs: the whole pipeline on `jenkins-master` (`label 'built-in'`), and individual stages in a Docker container (`docker { image 'fedora:latest' }`) |
| `environment` | variables for all stages: package name, source folder (`lab6`), email address, repository folder |
| `stages` / `stage` | the stages: `Checkout`, `Version`, `ShellCheck`, `Test Script`, `Build`, `Test Installation`, `Publish` |
| `steps` | the commands of a stage: `sh` (shell), `echo`, `checkout scm`, `script` (a piece of Groovy code) |
| `parallel` | the stages inside run at the same time |
| `post` | actions after all stages: email, saving artifacts, cleaning the workspace |

Stage order:

```
Checkout -> Version -> ShellCheck -> Test Script -> Build (RPM | DEB) -> Test Installation (RPM | DEB) -> Publish
```

How the stages run in Docker:
- Docker is available only in the `jenkins-master` container (through `/var/run/docker.sock`, see lab 7), so the pipeline runs there: `agent { label 'built-in' }`. `built-in` is the standard label of the Master node.
- For a stage with `agent { docker { image '...' } }` Jenkins starts a container with that image next to itself, attaches the same `jenkins_home` folder to it and runs the `sh` commands inside. After the stage the container is removed.
- `args '-u root'` — the commands in the container run as `root`, so `dnf` and `apt-get` work without `sudo`.
- `reuseNode true` — the container works in the same workspace as the whole pipeline. So the packages built in `Build` are visible to the `Test Installation` and `Publish` stages and to `archiveArtifacts`.

What each stage does:

- **Checkout** — `checkout scm` downloads the repository from GitHub, `ls -la` shows the files.
- **Version** — takes the version from the latest git tag (self-study 5).
- **ShellCheck** — static analysis of the scripts (self-study 1).
- **Test Script** — `bash -n` (syntax check), running `count_files.sh` and the 12 tests from lab 6.
- **Build** — in parallel: **Build RPM** in `fedora:latest` (`rpmbuild -ba`, as in lab 4) and **Build DEB** in `ubuntu:latest` (`dpkg-buildpackage`, as in lab 5). The finished `.rpm` and `.deb` are copied to the workspace.
- **Test Installation** — in parallel: the RPM is installed in `oraclelinux:8` (`rpm -ivh`), the DEB in `ubuntu:latest` (`dpkg -i`). Both run `count_files`, and then the package is removed.
- **Publish** — puts the packages into the repository (self-study 4).
- **post** — `always`: an email with the result; `success`: `archiveArtifacts` saves the `.rpm` and `.deb` on the build page; `failure`: a message in the log; `cleanup`: `cleanWs()` cleans the workspace.

### Running

1. Start Jenkins from lab 7 (Ubuntu/WSL terminal):
   ```bash
   cd "/mnt/c/Users/vladn/OneDrive/Рабочий стол/5 семестр/OS/testFolderForGitTests/lab7"
   docker compose up -d
   ```
2. Start the mail server and the package repository. They connect to the `lab7_jenkins-net` network, so lab 7 must already be running.
   ```bash
   cd ../lab8
   docker compose up -d
   ```
   - http://localhost:8025 — Mailpit, the emails from Jenkins are shown here;
   - http://localhost:8081 — the package repository, empty for now.
3. Set up email in Jenkins: **Manage Jenkins -> System**.
   - **Jenkins Location -> System Admin e-mail address**: `jenkins@lab.local` (the sender).
   - **E-mail Notification -> SMTP server**: `mailpit`, in **Advanced** — **SMTP Port** `1025`, no login and no SSL.
   - **Test configuration by sending test e-mail** to `team@lab.local` — the email should appear in Mailpit.
4. Commit and push `lab8/` to GitHub (step 4 of the manual), because Jenkins takes the Jenkinsfile from there:
   ```bash
   git add lab8/Jenkinsfile lab8/docker-compose.yml
   git commit -m "Add Jenkinsfile for CI/CD pipeline"
   git push repos main
   ```
5. Create a job: **New Item -> `count-files-pipeline` -> Pipeline**, in the **Pipeline** section:
   - Definition: **Pipeline script from SCM**;
   - SCM: **Git**, Repository URL: `https://github.com/vlaaaaadislave/Lab.git` (the repository is public, no Credentials are needed);
   - Branch Specifier: `*/main`;
   - Script Path: `lab8/Jenkinsfile`.
6. **Build Now**. The progress is visible on the job page or in Blue Ocean (https://localhost/blue), and the log of each stage in **Console Output**. The first run takes longer, because Docker downloads the `fedora`, `ubuntu`, `oraclelinux` and `shellcheck` images.

### Checking

The first build (`#1`) failed before the stages, while fetching the Jenkinsfile, because of a git error (see "Differences from the lab manual", item 8). After the fix, build `#3` succeeded, so the package version is `1.0-3`: `1.0` comes from the `v1.0` tag, and `3` is the build number.

The build took about 10 minutes. Most of the time goes to installing `rpm-build`, `build-essential` and `debhelper` in the containers. There are also pauses between stages: `jenkins_home` is in OneDrive on the Windows drive, and Jenkins saves its state there slowly.

Build `#3` in Blue Ocean:
- all stages are green, and `Build` and `Test Installation` split into two parallel branches (RPM and DEB);
- at the bottom are the steps of the `Publish` stage and the `post` block: publishing to the repository (`dnf install ... createrepo_c ...`), the email (`SUCCESS: count-files-pipeline #3 v1.0-3 — Mail`), saving the artifacts (`*.rpm, *.deb — Archive the artifacts`) and cleaning the workspace (`Delete workspace when build is done`, which is `cleanWs()`).

<img src="screenshots/L8_pipeline.png" width="900" alt="Pipeline in Blue Ocean">

The build page:
- the name `#3 v1.0-3` is set in the `Version` stage;
- **Build Artifacts** (shown in Ukrainian in the screenshot) contains both packages saved by `archiveArtifacts`;
- **Revision** `661e266` is the commit with the Jenkinsfile that Jenkins took from GitHub.

<img src="screenshots/L8_artifacts.png" width="700" alt="Build page with artifacts">

The email in Mailpit (http://localhost:8025): from `jenkins@lab.local` to `team@lab.local`, the subject has the result and the version, the body has a link to the build. Below it in the list is the test email from step 3 of "Running".

<img src="screenshots/L8_email.png" width="900" alt="Email from Jenkins in Mailpit">

The repository (http://localhost:8081) now has the folders `rpm/` (the package and `repodata/`) and `deb/` (the package and `Packages`). The package installs from the repository in a clean container, like a regular program:
```bash
docker run --rm --network lab7_jenkins-net fedora:latest \
    dnf install -y --nogpgcheck --repofrompath=lab,http://packages-repo/rpm --repo=lab count-files

docker run --rm --network lab7_jenkins-net ubuntu:latest sh -c \
    'echo "deb [trusted=yes] http://packages-repo/deb ./" > /etc/apt/sources.list.d/lab.list &&
     apt-get update && apt-get install -y count-files && count_files'
```
- `[trusted=yes]` and `--nogpgcheck` are needed because the packages in the repository are not signed.
- During `apt-get update` there are lines `Ign: ... Release` and `Err: ... Packages`: apt looks for the `Release` file and for compressed versions of `Packages`, which this repository does not have, and then takes the plain `Packages`.

Result of the second command:
- apt downloaded `count-files_1.0-3_all.deb` from `http://packages-repo/deb` and installed it (`Setting up count-files (1.0-3)`);
- `postinst` printed its messages, and `count_files` counted the files in `/etc`;
- the lines `debconf: ... falling back to frontend: Noninteractive` do not break anything: the container has no terminal, so debconf cannot ask anything and uses the default values.

<img src="screenshots/L8_repo_install.png" width="900" alt="Installing count-files from the repository with apt">

### Self-study tasks

1. **ShellCheck** — the `ShellCheck` stage runs `shellcheck` in the `koalaman/shellcheck-alpine:stable` container for `count_files.sh` and the test script. If ShellCheck finds something, the pipeline stops and the packages are not built. One rule is disabled, `SC1090`: the script loads the config with `source "$CONFIG_FILE"`, and ShellCheck cannot open a file whose path is in a variable.
2. **Parallel build** — the `Build RPM` and `Build DEB` stages are inside a `parallel` block, so they run at the same time, each in its own container. The installation check also runs in parallel. The next stage starts only when both parallel stages succeed.
3. **Email notifications** — in `post { always { mail ... } }` Jenkins sends an email after every build, successful or not: the subject has the result (`SUCCESS`/`FAILURE`), the job name and the version, the body has a link to the build. No real mail is used; the emails are received by the test mail server **Mailpit** from `lab8/docker-compose.yml`. It accepts any email and shows it in the browser, so no passwords or real addresses are needed. For real email, the Jenkins settings use the SMTP server of a mail service with a login and password instead of `mailpit`.
4. **Publishing to a repository** — the `Publish` stage in the `fedora:latest` container:
   - copies the `.rpm` to `packages-repo/rpm/` and the `.deb` to `packages-repo/deb/`;
   - updates the indexes: `createrepo_c` creates `repodata/` for `dnf`, and `dpkg-scanpackages` creates the `Packages` file for `apt`.

   The folder is `jenkins_home/packages-repo`, and the `packages-repo` container (Apache) serves it over HTTP. The packages from every build are added, so all versions stay in the repository. How to install a package from the repository is shown in "Checking".
5. **Tagging and versioning** — the package version comes from the latest git tag (`git describe --tags`): tag `v1.0` -> version `1.0`. The Jenkins build number becomes the release, so every build gives a new version (`1.0-1`, `1.0-2`, ...). The version is put with `sed` into a copy of the spec (`Version`, `Release` and the messages in `%pre`/`%post`) and into the first line of `debian/changelog`, and the Jenkins build gets the name `#N v1.0-N`. To release a new version, it is enough to create a tag, and the next build gives `2.0-N`:
   ```bash
   git tag v2.0
   git push repos v2.0       # GitHub Actions from lab 6 will also create the v2.0 release
   ```

### Differences from the lab manual

1. **The Jenkinsfile is in `lab8/`, not in the root**, because each lab has its own folder in the repository. So the Script Path of the job is `lab8/Jenkinsfile`. The script and the packaging files are taken from `lab6/` (the `SRC` variable) instead of being copied again.
2. **`agent { label 'built-in' }` instead of `agent any`.** Docker is only in `jenkins-master`. With `agent any` Jenkins could send the build to an agent from lab 7 (for example, `agent-python`), and the `docker` stages would fail with `docker: not found`.
3. **`reuseNode true` in the `docker` stages.** Without it each such stage gets a separate workspace (`workspace@2`), and the built packages reach neither the check stages nor `archiveArtifacts`.
4. **`cleanWs()` was moved from `always` to `cleanup`.** The `post` blocks run in the order `always` -> `failure`/`success` -> `cleanup`. In the manual `always` cleaned the folder before `success` archived the packages, and `archiveArtifacts` failed with `No artifacts found`.
5. **The RPM is built from three files** (script, config, man page), as in lab 6, because the spec requires it. The version in the spec and `changelog` is set with `sed` (self-study 5), and `PACKAGE_VERSION` comes from the tag instead of being set in `environment`.
6. **The DEB is built in the container's `/tmp`, not in the workspace.** `jenkins_home` is on the Windows drive, where all files have `rwxrwxrwx` permissions. debhelper treats an executable `debian/install` as a script, tries to run it and fails (`debian/install (executable config) returned exit code 127`). In `/tmp` permissions work normally, so there `debian/install` is made a regular file (`chmod -x`) and `debian/rules` an executable one (`chmod +x`). Also, `devscripts` is not installed (`dpkg-buildpackage` is in `build-essential`), and `DEBIAN_FRONTEND=noninteractive` keeps `apt-get` from asking anything.
7. **`Test Script` also runs the tests from lab 6**, not only `bash -n` and the script itself.
8. **`git config --system --add safe.directory '*'` was added to the Master Dockerfile** (`lab7/jenkins/master/Dockerfile`). Jenkins runs as `root`, while the files in `jenkins_home` on the Windows drive belong to the `jenkins` user. Because of this, git treated the folders as "someone else's", and the first build failed with `fatal: not in a git directory` (in git itself — `detected dubious ownership`). This line allows git to work with such folders.

---

## Author

Vlad Nasinnuk — <vladnasinnuk@gmail.com>
