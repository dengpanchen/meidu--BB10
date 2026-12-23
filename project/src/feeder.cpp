#include "qappslibrary.h"

#include "epub_core/epub_document.h"
#include "epub_core/types.h"

#include <QByteArray>
#include <QFile>
#include <QMap>
#include <QFileInfo>
#include <QMap>
#include <QPointer>
#include <QRegExp>
#include <QTextCodec>
#include <QVariant>
#include <bb/cascades/GroupDataModel>
#include <bb/cascades/ItemGrouping>

#include <algorithm>
#include <vector>

using namespace bb::cascades;
using namespace epubcore;

namespace {

const int PAGE_SIZE = 30;

class UnifiedDocument : public DocumentModel {
public:
    std::vector<Paragraph> paragraphsData;
    std::vector<TocEntry> tocData;
    int64_t total;
    UnifiedDocument() : total(0) {}
    const std::vector<Paragraph>& paragraphs() const { return paragraphsData; }
    int64_t totalLength() const { return total; }
    const std::vector<TocEntry>& toc() const { return tocData; }
    std::vector<SearchHit> search(const U16String& word) const {
        return searchDocument(*this, word);
    }
};

struct FeederState {
    QPointer<Book> book;
    QByteArray raw;
    QString encode;
    bool isEpub;
    UnifiedDocument doc;
    GroupDataModel* modelText;
    GroupDataModel* modelSearchResult;
    GroupDataModel* modelChapterResult;
    int firstIndex;
    int nextIndex;

    FeederState()
        : isEpub(false), modelText(0), modelSearchResult(0),
          modelChapterResult(0), firstIndex(0), nextIndex(0) {}

    void buildTxt(const QString& codecName) {
        QTextCodec* codec = QTextCodec::codecForName(codecName.toLatin1());
        if (!codec) codec = QTextCodec::codecForName("GBK");
        if (!codec) codec = QTextCodec::codecForLocale();
        QString text = codec ? codec->toUnicode(raw) : QString::fromUtf8(raw);
        doc.paragraphsData.clear();
        doc.tocData.clear();
        doc.total = 0;
        QStringList lines = text.split(QChar('\n'), QString::KeepEmptyParts);
        for (int i = 0; i < lines.size(); ++i) {
            QString line = lines.at(i);
            if (line.endsWith(QChar('\r'))) line.chop(1);
            Paragraph p;
            p.offset = doc.total;
            p.plain.assign(reinterpret_cast<const char16_t*>(line.utf16()), line.size());
            p.html = U16String();
            p.chapterIndex = 0;
            doc.paragraphsData.push_back(p);
            doc.total += (int64_t)p.plain.size() + 1;
        }
        QRegExp chapterRe(QString::fromUtf8("第[\\d一二三四五六七八九十百千零〇]+[章节]"));
        for (size_t i = 0; i < doc.paragraphsData.size(); ++i) {
            const Paragraph& p = doc.paragraphsData[i];
            QString line = QString::fromUtf16(reinterpret_cast<const ushort*>(p.plain.data()), p.plain.size());
            if (chapterRe.indexIn(line) >= 0) {
                TocEntry e;
                e.title.assign(reinterpret_cast<const char16_t*>(line.utf16()), line.size());
                if (e.title.size() > 80) e.title = e.title.substr(0, 80);
                e.offset = p.offset;
                e.spineIndex = 0;
                doc.tocData.push_back(e);
            }
        }
    }

    void appendItem(int index) {
        const Paragraph& p = doc.paragraphsData[index];
        QVariantMap m;
        m["id"] = (qint64)p.offset;
        m["name"] = QString::fromUtf16(reinterpret_cast<const ushort*>(p.html.data()), p.html.size());
        modelText->insert(m);
    }

    void appendRange(int begin, int end) {
        for (int i = begin; i < end && i < (int)doc.paragraphsData.size(); ++i) appendItem(i);
    }

    int indexForOffset(qint64 pos) const {
        const std::vector<Paragraph>& ps = doc.paragraphsData;
        int lo = 0, hi = (int)ps.size();
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (ps[mid].offset <= pos) lo = mid + 1;
            else hi = mid;
        }
        return lo > 0 ? lo - 1 : 0;
    }
};

FeederState* fs = 0;

} // namespace

Feeder::Feeder(QObject* parent) : QObject(parent) {
    if (!fs) {
        fs = new FeederState();
        fs->modelText = new GroupDataModel(this);
        fs->modelSearchResult = new GroupDataModel(this);
        fs->modelChapterResult = new GroupDataModel(this);
        fs->modelText->setGrouping(ItemGrouping::None);
        fs->modelText->setSortingKeys(QStringList() << "id");
        fs->modelSearchResult->setGrouping(ItemGrouping::None);
        fs->modelSearchResult->setSortingKeys(QStringList() << "offset");
        fs->modelChapterResult->setGrouping(ItemGrouping::None);
        fs->modelChapterResult->setSortingKeys(QStringList() << "offset");
    }
    init();
}

void Feeder::init() {
    fs->encode = "GBK";
    fs->isEpub = false;
}

QString Feeder::encode() const { return fs->encode; }
DataModel* Feeder::dataModelText() const { return fs->modelText; }
DataModel* Feeder::dataModelSearchResult() const { return fs->modelSearchResult; }
DataModel* Feeder::dataModelChapterResult() const { return fs->modelChapterResult; }

bool Feeder::openBook(Book* pBook) {
    if (!pBook) return false;
    fs->book = pBook;
    fs->raw.clear();
    fs->doc.paragraphsData.clear();
    fs->doc.tocData.clear();
    fs->doc.total = 0;
    fs->modelText->clear();
    fs->modelSearchResult->clear();
    fs->modelChapterResult->clear();
    fs->firstIndex = 0;
    fs->nextIndex = 0;

    QString path = pBook->path();
    QFileInfo fi(path);
    fs->isEpub = (pBook->encode().compare("EPUB", Qt::CaseInsensitive) == 0) ||
                 fi.suffix().compare("epub", Qt::CaseInsensitive) == 0;
    if (fs->isEpub) {
        pBook->setEncode("EPUB");
        fs->encode = "EPUB";
        EpubDocument epub;
        std::string err;
        if (!epub.load(std::string(path.toLocal8Bit().constData()), &err)) return false;
        fs->doc.paragraphsData = epub.paragraphs();
        fs->doc.tocData = epub.toc();
        fs->doc.total = epub.totalLength();
        pBook->setLength(fs->doc.total);
        qint64 oldPos = pBook->lastPosition();
        if (oldPos > fs->doc.total) pBook->setLastPosition(fs->doc.total);
        emit newEncode("EPUB");
    } else {
        QFile f(path);
        if (!f.open(QIODevice::ReadOnly)) return false;
        fs->raw = f.readAll();
        f.close();
        QString enc = pBook->encode().isEmpty() ? "GBK" : pBook->encode();
        fs->encode = enc;
        qint64 oldPos = pBook->lastPosition();
        fs->buildTxt(enc);
        // Migrate legacy byte offsets to UTF-16 character offsets once
        if (oldPos > fs->doc.total && oldPos <= fs->raw.size()) {
            QTextCodec* codec = QTextCodec::codecForName(enc.toLatin1());
            if (codec) {
                QString prefix = codec->toUnicode(fs->raw.left((int)oldPos));
                U16String u(reinterpret_cast<const char16_t*>(prefix.utf16()), prefix.size());
                int64_t pos = 0;
                for (size_t i = 0; i < fs->doc.paragraphsData.size(); ++i) {
                    const Paragraph& p = fs->doc.paragraphsData[i];
                    if (p.offset + (int64_t)p.plain.size() >= (int64_t)u.size()) break;
                    pos = p.offset + (int64_t)p.plain.size() + 1;
                }
                oldPos = pos;
            }
        }
        pBook->setLength(fs->doc.total);
        pBook->setLastPosition(qMin(oldPos, fs->doc.total));
        emit newEncode(enc);
    }
    jumpTo(pBook->lastPosition());
    return true;
}

bool Feeder::isStart() const { return fs->firstIndex <= 0; }
bool Feeder::isEnd() const { return fs->nextIndex >= (int)fs->doc.paragraphsData.size(); }

void Feeder::loadNext() {
    int n = (int)fs->doc.paragraphsData.size();
    int end = qMin(fs->nextIndex + PAGE_SIZE, n);
    fs->appendRange(fs->nextIndex, end);
    fs->nextIndex = end;
    emit newPosition(fs->nextIndex < n ? fs->doc.paragraphsData[fs->nextIndex].offset : fs->doc.total);
}

void Feeder::loadPrev() {
    int begin = qMax(0, fs->firstIndex - PAGE_SIZE);
    fs->appendRange(begin, fs->firstIndex);
    fs->firstIndex = begin;
}

void Feeder::jumpTo(qint64 newPosition) {
    int idx = fs->indexForOffset(newPosition);
    fs->firstIndex = idx;
    fs->nextIndex = idx;
    emit newPosition(newPosition);
}

void Feeder::clear() {
    fs->modelText->clear();
    fs->firstIndex = 0;
    fs->nextIndex = 0;
}

void Feeder::setEncode(const QString& newEncode) {
    if (fs->isEpub) {
        fs->encode = "EPUB";
        if (fs->book) fs->book->setEncode("EPUB");
        emit newEncode("EPUB");
        return;
    }
    fs->encode = newEncode;
    if (fs->book) fs->book->setEncode(newEncode);
    fs->buildTxt(newEncode);
    clear();
    if (fs->book) jumpTo(fs->book->lastPosition());
    emit newEncode(newEncode);
}

void Feeder::search(const QString& word) {
    fs->modelSearchResult->clear();
    U16String needle(reinterpret_cast<const char16_t*>(word.utf16()), word.size());
    std::vector<SearchHit> hits = fs->doc.search(needle);
    for (size_t i = 0; i < hits.size(); ++i) {
        QVariantMap m;
        m["name"] = QString::fromUtf16(reinterpret_cast<const ushort*>(hits[i].snippet.data()),
                                       hits[i].snippet.size());
        m["offset"] = (qint64)hits[i].offset;
        fs->modelSearchResult->insert(m);
    }
}

void Feeder::searchChapter(const QString& searchWord) {
    fs->modelChapterResult->clear();
    if (fs->isEpub) {
        const std::vector<TocEntry>& toc = fs->doc.toc();
        for (size_t i = 0; i < toc.size(); ++i) {
            QVariantMap m;
            m["name"] = QString::fromUtf16(reinterpret_cast<const ushort*>(toc[i].title.data()),
                                           toc[i].title.size());
            m["offset"] = (qint64)toc[i].offset;
            fs->modelChapterResult->insert(m);
        }
        return;
    }
    QRegExp rx(searchWord, Qt::CaseInsensitive);
    const std::vector<Paragraph>& ps = fs->doc.paragraphsData;
    for (size_t i = 0; i < ps.size(); ++i) {
        QString line = QString::fromUtf16(reinterpret_cast<const ushort*>(ps[i].plain.data()),
                                          ps[i].plain.size());
        int at = rx.indexIn(line);
        if (at >= 0) {
            QVariantMap m;
            m["name"] = line;
            m["offset"] = (qint64)ps[i].offset + at;
            fs->modelChapterResult->insert(m);
        }
    }
}

QString Feeder::getSampleText(const QString& encode) {
    if (fs->isEpub) {
        if (fs->doc.paragraphsData.empty()) return QString();
        U16String sample;
        for (size_t i = 0; i < fs->doc.paragraphsData.size() && sample.size() < 512; ++i) {
            sample += fs->doc.paragraphsData[i].plain;
            sample += u'\n';
        }
        return QString::fromUtf16(reinterpret_cast<const ushort*>(sample.data()), sample.size());
    }
    QTextCodec* codec = QTextCodec::codecForName(encode.toLatin1());
    if (!codec) codec = QTextCodec::codecForName("GBK");
    if (!codec) return QString();
    QString text = codec->toUnicode(fs->raw.left(4096));
    return text.left(512);
}
