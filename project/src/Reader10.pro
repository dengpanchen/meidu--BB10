# BB10 Cascades native project (Device-Release, armle-v7)
# Build with BlackBerry 10 NDK / Momentics, then copy Reader10.so into the BAR.
TEMPLATE = app
TARGET = Reader10.so
CONFIG += c++11
QT += core gui declarative sql xmlpatterns
CONFIG -= app_bundle

INCLUDEPATH += $$PWD/epub_core

HEADERS += \
    $$PWD/qappslibrary.h \
    $$PWD/database.h \
    $$PWD/epub_core/types.h \
    $$PWD/epub_core/inflate.h \
    $$PWD/epub_core/zip_reader.h \
    $$PWD/epub_core/xml_util.h \
    $$PWD/epub_core/xhtml_to_html.h \
    $$PWD/epub_core/epub_document.h

SOURCES += \
    $$PWD/main.cpp \
    $$PWD/models.cpp \
    $$PWD/setting.cpp \
    $$PWD/app.cpp \
    $$PWD/trackmanager.cpp \
    $$PWD/database.cpp \
    $$PWD/feeder.cpp \
    $$PWD/epub_core/types.cpp \
    $$PWD/epub_core/inflate.cpp \
    $$PWD/epub_core/zip_reader.cpp \
    $$PWD/epub_core/xml_util.cpp \
    $$PWD/epub_core/xhtml_to_html.cpp \
    $$PWD/epub_core/epub_document.cpp

LIBS += -lbbcascades -lbbdevice -lbbsystem -lbbdata -lbbmultimedia \
        -lQtDeclarative -lQtSql -lQtCore -lQtGui -lQtXmlPatterns -lbps

# To compile with the BB10 NDK command line:
#   source $BB10_NDK/bbndk-env.sh
#   qmake -platform qnx/common/cc-armle-v7 Reader10.pro
#   make
