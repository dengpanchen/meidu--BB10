#include "qappslibrary.h"

#include <QDateTime>
#include <QFile>
#include <QFileInfo>
#include <QTextCodec>
#include <bb/device/DisplayInfo>
#include <bb/system/Clipboard>

App::App(QObject* parent) : QObject(parent) {}

int App::getScreenWidth() const {
    bb::device::DisplayInfo info;
    return info.pixelSize().width();
}

int App::getScreenHeight() const {
    bb::device::DisplayInfo info;
    return info.pixelSize().height();
}

bool App::deleteFile(const QString& filePath) {
    QFile f(filePath);
    return f.exists() && f.remove();
}

QString App::toEncode(const QString& input) const {
    return QString::fromUtf8(input.toUtf8());
}

QString App::encodeQString(const QString& input) const {
    return input;
}

QString App::toTimeString(quint64 ms, const QString& format) const {
    return QDateTime::fromMSecsSinceEpoch((qint64)ms).toString(format);
}

quint32 App::getFileSize(const QString& filePath) const {
    QFileInfo fi(filePath);
    return fi.exists() ? (quint32)fi.size() : 0;
}

QString App::getColor(int color) const {
    static const char* palette[] = {
        "#000000", "#ffffff", "#333333", "#556B2F", "#8B4513", "#000080",
        "#800000", "#008080", "#4B0082", "#808080"
    };
    if (color < 0 || color >= (int)(sizeof(palette) / sizeof(palette[0]))) return "#000000";
    return QString::fromLatin1(palette[color]);
}

bool App::copyText(const QByteArray& text) {
    bb::system::Clipboard clipboard;
    clipboard.clear();
    return clipboard.insert("text/plain", text);
}

QString App::RecPath() const {
    return QString("/accounts/1000/shared/books");
}

QString App::parseParentId(const QString& path) const {
    QString p = path;
    while (p.endsWith('/') && p.size() > 1) p.chop(1);
    int slash = p.lastIndexOf('/');
    return slash <= 0 ? QString("/") : p.left(slash);
}

QString App::parseParentPathOfParent(const QString& path) const {
    return parseParentId(parseParentId(path));
}

void App::onSystemLanguageChanged() {
    emit systemLanguageChanged();
}
