# BB10 Cascades ARMv7 build (GitHub Actions / bb10-toolchain container)
cmake_minimum_required(VERSION 3.20)
project(Reader10 LANGUAGES CXX)

set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/arm/o.le-v7-g")
include(BB10Qt4)

qt4_wrap_cpp(MOC_SOURCES src/qappslibrary.h)

# BB10 Qnx/Cascades entry points are ET_DYN shared objects with SONAME and an
# exported main(), loaded by the launcher via dlopen (matching the original BAR).
add_library(Reader10.so SHARED
    src/main.cpp
    src/models.cpp
    src/setting.cpp
    src/app.cpp
    src/trackmanager.cpp
    src/database.cpp
    src/feeder.cpp
    src/epub_core/types.cpp
    src/epub_core/inflate.cpp
    src/epub_core/zip_reader.cpp
    src/epub_core/xml_util.cpp
    src/epub_core/xhtml_to_html.cpp
    src/epub_core/epub_document.cpp
    ${MOC_SOURCES}
)

set_target_properties(Reader10.so PROPERTIES PREFIX "" SUFFIX "")
target_compile_options(Reader10.so PRIVATE -std=gnu++11)
target_link_options(Reader10.so PRIVATE -Wl,-soname,Reader10.so)
if(NOT DEFINED ENV{QNX_TARGET})
    set(ENV{QNX_TARGET} "/opt/bb10-sdk/target/qnx6")
endif()
set(QT4_INC "$ENV{QNX_TARGET}/usr/include/qt4")
target_include_directories(Reader10.so PRIVATE src src/epub_core
    "${QT4_INC}/QtSql" "${QT4_INC}/QtGui" "${QT4_INC}/QtNetwork"
    "${QT4_INC}/QtXmlPatterns" "${QT4_INC}/QtScript" "${QT4_INC}/QtSvg")
target_link_libraries(Reader10.so PRIVATE
    bbcascades bbdevice bbsystem bbdata bbmultimedia
    QtDeclarative QtSql QtGui QtNetwork QtCore QtXmlPatterns
    sqlite3 z bps
)
