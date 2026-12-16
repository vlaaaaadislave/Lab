Name:           count-files
Version:        2.0
Release:        1%{?dist}
Summary:        Count files in a directory

License:        MIT
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch

Requires:       bash
Requires:       coreutils
Requires:       findutils
Requires:       gawk

%description
A Bash script that counts files in a directory.
Supports recursive search, filtering by file extension,
configuration file and calculation of total file size.

%pre
echo "Preparing to install count-files 2.0"

%post
echo "count-files 2.0 has been installed"

%prep
%autosetup

%build


%install
mkdir -p %{buildroot}%{_bindir}
mkdir -p %{buildroot}%{_sysconfdir}
mkdir -p %{buildroot}%{_mandir}/man1

install -m 755 count_files_v3.sh %{buildroot}%{_bindir}/count_files
install -m 644 count-files.conf %{buildroot}%{_sysconfdir}/count-files.conf
install -m 644 count_files.1 %{buildroot}%{_mandir}/man1/count_files.1

%files
%{_bindir}/count_files
%config(noreplace) %{_sysconfdir}/count-files.conf
%{_mandir}/man1/count_files.1*

%changelog
* Wed Dec 16 2026 User <vladnasinnuk@gmail.com> - 2.0-1
- Added recursive search and extension filtering
- Added configuration file and man page
