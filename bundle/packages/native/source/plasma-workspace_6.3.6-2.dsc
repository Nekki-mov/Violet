-----BEGIN PGP SIGNED MESSAGE-----
Hash: SHA512

Format: 3.0 (quilt)
Source: plasma-workspace
Binary: libbatterycontrol6, libcolorcorrect6, libklipper6, libkmpris6, libkfontinst6, libkfontinstui6, libkworkspace6-6, libnotificationmanager1, libtaskmanager6, libweather-ion7, plasma-workspace, plasma-workspace-data, plasma-workspace-doc, plasma-workspace-dev
Architecture: any all
Version: 4:6.3.6-2
Maintainer: Debian Qt/KDE Maintainers <debian-qt-kde@lists.debian.org>
Uploaders: Aurélien COUDERC <coucouf@debian.org>, Patrick Franz <deltaone@debian.org>,
Homepage: https://invent.kde.org/plasma/plasma-workspace
Standards-Version: 4.7.2
Vcs-Browser: https://salsa.debian.org/qt-kde-team/kde/plasma-workspace
Vcs-Git: https://salsa.debian.org/qt-kde-team/kde/plasma-workspace.git
Build-Depends: debhelper-compat (= 13), dh-sequence-kf6, dh-sequence-pkgkde-symbolshelper, dh-sequence-sodeps, appmenu-gtk3-module, breeze-dev (>= 4:6.3.4~), cmake (>= 3.16~), extra-cmake-modules (>= 6.10.0~), kded6-dev (>= 6.10.0~), kirigami-addons-dev (>= 1.0.0~), kscreenlocker-dev (>= 6.3.4~), kwayland-dev (>= 4:6.3.4~), kwin-dev (>= 4:6.3.4~), libappstreamqt-dev (>= 1.0.0~), libcanberra-dev, libdbus-1-dev, libdrm-dev, libfontconfig-dev, libice-dev, libicu-dev, libkexiv2qt6-dev, libkf6archive-dev (>= 6.10.0~), libkf6auth-dev (>= 6.10.0~), libkf6baloo-dev (>= 6.2.0~), libkf6coreaddons-dev (>= 6.10.0~), libkf6crash-dev (>= 6.10.0~), libkf6dbusaddons-dev (>= 6.10.0~), libkf6declarative-dev (>= 6.10.0~), libkf6doctools-dev (>= 6.10.0~), libkf6globalaccel-dev (>= 6.10.0~), libkf6guiaddons-dev (>= 6.10.0~), libkf6holidays-dev (>= 6.2.0~), libkf6i18n-dev (>= 6.10.0~), libkf6iconthemes-dev (>= 6.10.0~), libkf6idletime-dev (>= 6.10.0~), libkf6itemmodels-dev (>= 6.10.0~), libkf6kcmutils-dev (>= 6.10.0~), libkf6kio-dev (>= 6.10.0~), libkf6networkmanagerqt-dev (>= 6.10.0~), libkf6newstuff-dev (>= 6.10.0~), libkf6notifications-dev (>= 6.10.0~), libkf6notifyconfig-dev (>= 6.10.0~), libkf6package-dev (>= 6.10.0~), libkf6parts-dev (>= 6.10.0~), libkf6prison-dev (>= 6.10.0~), libkf6runner-dev (>= 6.10.0~), libkf6statusnotifieritem-dev (>= 6.10.0~), libkf6svg-dev (>= 6.10.0~), libkf6texteditor-dev (>= 6.10.0~), libkf6textwidgets-dev (>= 6.10.0~), libkf6unitconversion-dev (>= 6.10.0~), libkf6userfeedback-dev (>= 6.2.0~), libkf6wallet-dev (>= 6.10.0~), libkirigami-dev (>= 6.10.0~), libkpipewire-dev (>= 6.3.4~), libkscreen-dev (>= 4:6.3.4~), libksysguard-dev (>= 4:6.3.4~), liblayershellqtinterface-dev (>= 6.3.4~), libpackagekitqt6-dev, libphonon4qt6-dev (>= 4:4.6.60~), libphonon4qt6experimental-dev, libpipewire-0.3-dev, libplasma-dev (>= 6.3.4~), libplasma5support-dev (>= 4:6.3.4~), libplasmaactivities-dev (>= 6.3.4~), libplasmaactivitiesstats-dev (>= 6.3.4~), libpolkit-qt6-1-dev, libqalculate-dev (>= 2.0~), libquickcharts-dev (>= 6.10.0~), libsm-dev, libsystemd-dev, libudev-dev, libwayland-dev, libx11-dev, libxcb-composite0-dev, libxcb-cursor-dev, libxcb-damage0-dev, libxcb-image0-dev, libxcb-randr0-dev, libxcb-shape0-dev, libxcb-util-dev, libxcb-xfixes0-dev, libxcb1-dev, libxcursor-dev, libxfixes-dev, libxft-dev, libxrender-dev, libxtst-dev, pkgconf, plasma-wayland-protocols (>= 1.6~), qcoro-qt6-dev, qml6-module-org-kde-prison, qt6-5compat-dev (>= 6.7.0~), qt6-base-dev (>= 6.7.0~), qt6-declarative-dev (>= 6.7.0~), qt6-declarative-private-dev, qt6-positioning-dev (>= 6.7.0~), qt6-shadertools-dev (>= 6.7.0~), qt6-svg-dev (>= 6.7.0~), qt6-wayland-dev (>= 6.6.0~), qt6-wayland-private-dev (>= 6.6.0~), systemd-dev, zlib1g-dev
Package-List:
 libbatterycontrol6 deb libs optional arch=any
 libcolorcorrect6 deb libs optional arch=any
 libkfontinst6 deb libs optional arch=any
 libkfontinstui6 deb libs optional arch=any
 libklipper6 deb libs optional arch=any
 libkmpris6 deb libs optional arch=any
 libkworkspace6-6 deb libs optional arch=any
 libnotificationmanager1 deb libs optional arch=any
 libtaskmanager6 deb libs optional arch=any
 libweather-ion7 deb libs optional arch=any
 plasma-workspace deb kde optional arch=any
 plasma-workspace-data deb kde optional arch=all
 plasma-workspace-dev deb libdevel optional arch=any
 plasma-workspace-doc deb kde optional arch=all
Checksums-Sha1:
 05938d2882ac14cf832004b1d2f3530b552de902 19107548 plasma-workspace_6.3.6.orig.tar.xz
 830accc047c029caae4be6620d7efa9a12a921bf 488 plasma-workspace_6.3.6.orig.tar.xz.asc
 540019dee401fa586d445d126bdd0f8768d11055 97844 plasma-workspace_6.3.6-2.debian.tar.xz
Checksums-Sha256:
 5a572c78587018bc7b64cf7fd691a8f058fde030ffcb988e1e4d7c01a3e878c0 19107548 plasma-workspace_6.3.6.orig.tar.xz
 bb9a8039186cbcd915c44e5329013d36535b01cf2c487ffa5f841bb352cafe8e 488 plasma-workspace_6.3.6.orig.tar.xz.asc
 2054e2f36c4a0029f82b3e07cfd48751070b4ac823bce8fc7b6dc5c966e7a7af 97844 plasma-workspace_6.3.6-2.debian.tar.xz
Files:
 3bda9f902fa9121fbef093c370bc7fd6 19107548 plasma-workspace_6.3.6.orig.tar.xz
 1798155adef289ad7d6207558a60076f 488 plasma-workspace_6.3.6.orig.tar.xz.asc
 b534bed5ae9fef26585f6ab52d707a6e 97844 plasma-workspace_6.3.6-2.debian.tar.xz

-----BEGIN PGP SIGNATURE-----

iQJHBAEBCgAxFiEEIW//QAAaDgcOKDsfcaflM/KRoyQFAmh+apITHGNvdWNvdWZA
ZGViaWFuLm9yZwAKCRBxp+Uz8pGjJIiLD/9sBJuhXb2LkYDtBbIyHYZNUAiuFtwm
DczAJzvs/z9C+ReIvT4Oqc9w7dJ/k/wOamvtUy6f+SK0HCoQ6YGCwj/CcS9MWFpR
zCx89vZ/VO9e9Sf+Fl25hFIZpncfAQHD2kWGmz3mNEIT7yzx8Tczsmgv0wn6VUUJ
wMFcDVRVzvOPut2rsIGMZATf1FdHkDjxBUpsmpVtQAF+tLzW/Gv+/GRk8P6BUEfZ
flLMOE+95f/ny1Z3S79WatPqCpiQ34enFPqVmTmFCvENnrTqRMLH8uMWryObXhKO
dChmh2uEytgWkbT68i6w4tWsYGfk6qQkuPT9IEgZcsfFE45rg5iwUb6bwyHUik1r
OpWN5yGCM6FukZZDedrTjtTH4nBRPYXfQHV/RBYvxQRo8doYauv3JYO3jo583XUS
d89t0/yeaCQEy/jdRFJPuy4ZQeDVlpXNRSxQykNrw2Yqhj365zLbCZZbapgUzyZ6
CbaJ4PmigZt2Rw2C2Uo+ExbkJVDW7NoBuCuso9t1NNOULc0gPjP6YmLdl4YVroxQ
PIOGHgYDDMkBGHTPixhkWKk6ImASAdDAKHzM7DWLE9EGaZFu8rQsbgKfAL+Zrg//
jVEvw498SztGl5E6nxW78ypfE85sdz3JmlsjLJrIvZs3l8JSCmnSJX/jiNtTeR47
pSqA9F3DyjdC4A==
=lUCC
-----END PGP SIGNATURE-----
