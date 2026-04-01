%include %{_sourcedir}/defines.inc

%global __provides_exclude_from ^%{_datadir}/%{name}/lib/.*$
%global __requires_exclude %{_flutter_excludes}

Name: %{orgName}.%{appName}%{?flavor}
Summary: JetHabit — habit tracker for Aurora OS
Version: %{appVersion}
Release: 1
License: Proprietary
Source0: %{name}-%{version}.tar.zst

%description
%{summary}.

JetHabit tracks daily habits and health metrics.
Features:
- Daily habit checklist with day navigation
- Health tracker with line graph
- Statistics with completion rates
- Projects for habit grouping
- Customizable theme (5 colour palettes, dark mode, font size)

%prep
%autosetup

%build
%cmake -GNinja \
    -DCMAKE_BUILD_TYPE=%{_flutter_build_type} \
    -DPSDK_VERSION=%{_flutter_psdk_version} \
    -DPSDK_MAJOR=%{_flutter_psdk_major} \
    -DFLUTTER_PROJECT_NAME=%{name}
%ninja_build

%install
%ninja_install

%files
%{_bindir}/%{name}
%{_datadir}/%{name}/*
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
