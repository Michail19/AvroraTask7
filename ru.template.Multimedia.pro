TARGET = ru.template.Multimedia

CONFIG += \
    auroraapp

PKGCONFIG += \

SOURCES += \
    src/audiorecorder.cpp \
    src/main.cpp \

HEADERS += \
    src/audiorecorder.h

QT += multimedia

DISTFILES += \
    qml/pages/DictaphonePage.qml \
    qml/pages/PlaylistPage.qml \
    qml/pages/SoundEffectPage.qml \
    qml/pages/VideoPlayerPage.qml \
    qml/pages/main.qml \
    rpm/ru.template.Multimedia.spec \

AURORAAPP_ICONS = 86x86 108x108 128x128 172x172

CONFIG += auroraapp_i18n

TRANSLATIONS += \
    translations/ru.template.Multimedia.ts \
    translations/ru.template.Multimedia-ru.ts \

OTHER_FILES += soundeffects/*
soundeffects.files = soundeffects/*
soundeffects.path = /usr/share/$$TARGET/soundeffects
INSTALLS += soundeffects
