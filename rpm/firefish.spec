Name:       firefish
Version:    %{pkgver}
Release:    1
Summary:    Web browser based on Firefox
License:    MPLv2.0
URL:        https://github.com/DaDosDude/firefish
Source0:    firefish-payload.tar
AutoReqProv: no
%global debug_package %{nil}
%define __strip /bin/true
%define __os_install_post %{nil}

%description
Firefish is Firefox for Sailfish OS with a phone interface and hardware-accelerated
rendering. Unofficial community build, not made or supported by Mozilla.

%prep
%setup -q -c -T
tar -xf %{SOURCE0}

%install
mkdir -p %{buildroot}%{_libexecdir} %{buildroot}%{_datadir}/dbus-1/services %{buildroot}%{_sysconfdir}/sailjail/permissions %{buildroot}/opt/%{name} %{buildroot}%{_bindir} %{buildroot}%{_datadir}/applications %{buildroot}%{_datadir}/icons/hicolor/128x128/apps
cp -a firefox/. %{buildroot}/opt/%{name}/
install -m 755 launcher %{buildroot}%{_bindir}/%{name}
install -m 755 openurl %{buildroot}%{_bindir}/%{name}-openurl
install -m 2755 raise %{buildroot}%{_libexecdir}/%{name}-raise
install -m 644 io.github.dadosdude.Firefish.service %{buildroot}%{_datadir}/dbus-1/services/
install -m 755 firefish-set-default %{buildroot}%{_bindir}/%{name}-set-default
mkdir -p %{buildroot}%{_sysconfdir}/dconf/db/nemo.d
install -m 644 90-firefish-rotation.txt %{buildroot}%{_sysconfdir}/dconf/db/nemo.d/
install -m 644 Firefish.permission %{buildroot}%{_sysconfdir}/sailjail/permissions/Firefish.permission
install -m 644 %{name}.desktop %{buildroot}%{_datadir}/applications/%{name}.desktop
for n in 86 108 128 172 256; do
  install -D -m 644 %{_sourcedir}/icons/$n.png %{buildroot}%{_datadir}/icons/hicolor/${n}x${n}/apps/%{name}.png
done

%pre
# Update: ask a running Firefish to quit, which saves its tabs. Parts of it are loaded while it runs, and must not
# come from another version.
if [ "$1" -gt 1 ]; then
  running() {
    for p in /proc/[0-9]*; do
      case "$(readlink $p/exe 2>/dev/null)" in /opt/%{name}/firefox|"/opt/%{name}/firefox (deleted)") ;; *) continue ;; esac
      tr '\0' ' ' < $p/cmdline 2>/dev/null | grep -q '^/opt/%{name}/firefox --name ' && echo ${p#/proc/}
    done
  }
  pids=$(running)
  if [ -n "$pids" ]; then
    kill -TERM $pids 2>/dev/null || :
    for i in 1 2 3 4 5 6 7 8 9 10; do
      [ -z "$(running)" ] && break
      sleep 1
    done
  fi
fi
exit 0

%post
dconf update >/dev/null 2>&1 || :
update-desktop-database %{_datadir}/applications >/dev/null 2>&1 || :

%postun
dconf update >/dev/null 2>&1 || :
update-desktop-database %{_datadir}/applications >/dev/null 2>&1 || :

%files
%defattr(-,root,root,-)
/opt/%{name}
%{_bindir}/%{name}
%{_bindir}/%{name}-openurl
%{_bindir}/%{name}-set-default
%attr(2755,root,privileged) %{_libexecdir}/%{name}-raise
%{_datadir}/dbus-1/services/io.github.dadosdude.Firefish.service
%{_sysconfdir}/dconf/db/nemo.d/90-firefish-rotation.txt
%{_sysconfdir}/sailjail/permissions/Firefish.permission
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
