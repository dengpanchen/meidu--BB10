#include "database.h"

#include "epub_core/epub_document.h"

#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QMap>
#include <QSqlDatabase>
#include <QSqlError>
#include <QSqlQuery>
#include <QSqlRecord>
#include <QVariant>
#include <bb/cascades/GroupDataModel>
#include <bb/cascades/ItemGrouping>

#include <cmath>
#include <cstring>

using namespace bb::cascades;

namespace {

struct DbState {
    QSqlDatabase db;
    GroupDataModel* dataModelCategory;
    GroupDataModel* dataModelNote;
    GroupDataModel* dataModelBook;
    GroupDataModel* dataModelFavor;
    GroupDataModel* dataModelRecent;
    DbState()
        : dataModelCategory(0), dataModelNote(0), dataModelBook(0),
          dataModelFavor(0), dataModelRecent(0) {}
};

DbState* state = 0;
QMap<QString, qint64> g_epubLengthCache;

bool isEpubPath(const QString& path) {
    return path.endsWith(".epub", Qt::CaseInsensitive);
}

qint64 epubLengthOf(const QString& path) {
    QFileInfo fi(path);
    QString key = QString("%1|%2|%3").arg(path).arg((qint64)fi.lastModified().toMSecsSinceEpoch()).arg(fi.size());
    if (g_epubLengthCache.contains(key)) return g_epubLengthCache.value(key);
    epubcore::EpubDocument doc;
    qint64 len = 0;
    if (doc.load(std::string(path.toLocal8Bit().constData()))) len = doc.totalLength();
    g_epubLengthCache.insert(key, len);
    return len;
}

QVariant field(const QSqlQuery& q, const char* name) {
    return q.value(q.record().indexOf(QString::fromLatin1(name)));
}

QVariantMap bookToMap(const QSqlQuery& q) {
    QVariantMap m;
    m["id"] = q.value(0);
    m["name"] = q.value(1);
    m["path"] = q.value(2);
    m["lastPosition"] = q.value(3);
    m["lastTime"] = q.value(4);
    m["length"] = q.value(5);
    m["flag"] = q.value(6).toBool();
    m["encode"] = q.value(7);
    m["dir"] = 2;
    return m;
}

Book* bookFromQuery(const QSqlQuery& q) {
    Book* b = new Book();
    b->setId(q.value(0).toInt());
    b->setName(q.value(1).toString());
    b->setPath(q.value(2).toString());
    b->setLastPosition(q.value(3).toLongLong());
    b->setLastTime(q.value(4).toLongLong());
    b->setLength(q.value(5).toLongLong());
    b->setFlag(q.value(6).toBool());
    b->setEncode(q.value(7).toString());
    b->setDir(2);
    return b;
}

void populateModel(GroupDataModel* model, const QString& sql) {
    model->clear();
    QSqlQuery q(state->db);
    if (!q.exec(sql)) return;
    while (q.next()) model->insert(bookToMap(q));
}

} // namespace

Database::Database(QObject* parent) : QObject(parent) {
    if (!state) {
        state = new DbState();
        state->dataModelCategory = new GroupDataModel(this);
        state->dataModelNote = new GroupDataModel(this);
        state->dataModelBook = new GroupDataModel(this);
        state->dataModelFavor = new GroupDataModel(this);
        state->dataModelRecent = new GroupDataModel(this);
        state->dataModelCategory->setGrouping(ItemGrouping::None);
        state->dataModelNote->setGrouping(ItemGrouping::None);
        state->dataModelBook->setGrouping(ItemGrouping::None);
        state->dataModelBook->setSortingKeys(QStringList() << "name");
        state->dataModelFavor->setGrouping(ItemGrouping::None);
        state->dataModelFavor->setSortingKeys(QStringList() << "name");
        state->dataModelRecent->setGrouping(ItemGrouping::None);
        state->dataModelRecent->setSortingKeys(QStringList() << "lastTime");
    }
    createDatabase();
}

DataModel* Database::dataModelCategory() const { return state->dataModelCategory; }
DataModel* Database::dataModelNote() const { return state->dataModelNote; }
DataModel* Database::dataModelBook() const { return state->dataModelBook; }
DataModel* Database::dataModelFavor() const { return state->dataModelFavor; }
DataModel* Database::dataModelRecent() const { return state->dataModelRecent; }

bool Database::createDatabase() {
    QDir().mkpath("./data");
    if (!state->db.isValid()) {
        state->db = QSqlDatabase::addDatabase("QSQLITE", "readerpro");
        state->db.setDatabaseName("./data/qapps_br.db");
    }
    if (!state->db.isOpen() && !state->db.open()) return false;
    createBookTable();
    createSettingTable();
    if (!readSettingRecord()) createSettingRecord();
    return true;
}

bool Database::createBookTable() {
    return QSqlQuery(state->db).exec(
        "CREATE TABLE IF NOT EXISTS book ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT, name VARCHAR, path VARCHAR, "
        "lastPosition INTEGER, lastTime INTEGER, length INTEGER, flag BOOLEAN, encode VARCHAR);");
}

bool Database::dropBookTable() {
    return QSqlQuery(state->db).exec("DROP TABLE IF EXISTS book");
}

bool Database::createSettingTable() {
    return QSqlQuery(state->db).exec(
        "CREATE TABLE IF NOT EXISTS setting ("
        "id INTEGER, recVibrate BOOLEAN, recLedBlink BOOLEAN, recSoundTip BOOLEAN, "
        "recWhenStart BOOLEAN, recKeepLightOn BOOLEAN, recBackground BOOLEAN, "
        "recFormatIndex INTEGER, recQualityIndex INTEGER, recGainIndex INTEGER, "
        "recPostIndex INTEGER, recStorageIndex INTEGER, recNoteAheadTime INTEGER, "
        "recTimeCounterFontIndex INTEGER, recDefaultFolderId INTEGER, "
        "playPauseWhenEdit BOOLEAN, playStepIndex INTEGER, playAutoPlay BOOLEAN, "
        "cmDelConfirm BOOLEAN, cmShowTip BOOLEAN, cmShowHelp VARCHAR, "
        "cmTimeIndex INTEGER, cmDateIndex INTEGER, cmThemeIndex INTEGER, "
        "cmPwd VARCHAR, cmPwdQ VARCHAR, cmPwdA VARCHAR, "
        "cmSortOrderIndex VARCHAR, cmSortByIndex VARCHAR, cmHumanizedTime VARCHAR);");
}

bool Database::dropSettingTable() {
    return QSqlQuery(state->db).exec("DROP TABLE IF EXISTS setting");
}

bool Database::createSettingRecord() {
    if (!g_appSetting) return false;
    QSqlQuery q(state->db);
    q.prepare("INSERT INTO setting (id, recVibrate, recLedBlink, recSoundTip, recWhenStart, "
              "recKeepLightOn, recBackground, recFormatIndex, recQualityIndex, recGainIndex, "
              "recPostIndex, recStorageIndex, recNoteAheadTime, recTimeCounterFontIndex, "
              "recDefaultFolderId, playPauseWhenEdit, playStepIndex, playAutoPlay, "
              "cmDelConfirm, cmShowTip, cmShowHelp, cmTimeIndex, cmDateIndex, cmThemeIndex, "
              "cmPwd, cmPwdQ, cmPwdA, cmSortOrderIndex, cmSortByIndex, cmHumanizedTime) "
              "VALUES(:id, :recVibrate, :recLedBlink, :recSoundTip, :recWhenStart, "
              ":recKeepLightOn, :recBackground, :recFormatIndex, :recQualityIndex, :recGainIndex, "
              ":recPostIndex, :recStorageIndex, :recNoteAheadTime, :recTimeCounterFontIndex, "
              ":recDefaultFolderId, :playPauseWhenEdit, :playStepIndex, :playAutoPlay, "
              ":cmDelConfirm, :cmShowTip, :cmShowHelp, :cmTimeIndex, :cmDateIndex, :cmThemeIndex, "
              ":cmPwd, :cmPwdQ, :cmPwdA, :cmSortOrderIndex, :cmSortByIndex, :cmHumanizedTime)");
    q.bindValue(":id", 1);
#define BIND(N, S) q.bindValue(":" S, g_appSetting->N());
    BIND(recVibrate, "recVibrate")
    BIND(recLedBlink, "recLedBlink")
    BIND(recSoundTip, "recSoundTip")
    BIND(recWhenStart, "recWhenStart")
    BIND(recKeepLightOn, "recKeepLightOn")
    BIND(recBackground, "recBackground")
    BIND(recFormatIndex, "recFormatIndex")
    BIND(recQualityIndex, "recQualityIndex")
    BIND(recGainIndex, "recGainIndex")
    BIND(recPostIndex, "recPostIndex")
    BIND(recStorageIndex, "recStorageIndex")
    BIND(recNoteAheadTime, "recNoteAheadTime")
    BIND(recTimeCounterFontIndex, "recTimeCounterFontIndex")
    BIND(recDefaultFolderId, "recDefaultFolderId")
    BIND(playPauseWhenEdit, "playPauseWhenEdit")
    BIND(playStepIndex, "playStepIndex")
    BIND(playAutoPlay, "playAutoPlay")
    BIND(cmDelConfirm, "cmDelConfirm")
    BIND(cmShowTip, "cmShowTip")
    BIND(cmShowHelp, "cmShowHelp")
    BIND(cmTimeIndex, "cmTimeIndex")
    BIND(cmDateIndex, "cmDateIndex")
    BIND(cmThemeIndex, "cmThemeIndex")
    BIND(cmPwd, "cmPwd")
    BIND(cmPwdQ, "cmPwdQ")
    BIND(cmPwdA, "cmPwdA")
    BIND(cmSortOrderIndex, "cmSortOrderIndex")
    BIND(cmSortByIndex, "cmSortByIndex")
    BIND(cmHumanizedTime, "cmHumanizedTime")
#undef BIND
    return q.exec();
}

bool Database::readSettingRecord() {
    if (!g_appSetting) return false;
    QSqlQuery q(state->db);
    if (!q.exec("SELECT * FROM setting WHERE id = 1") || !q.next()) return false;
    g_appSetting->setRecVibrate(field(q, "recVibrate").toBool());
    g_appSetting->setRecLedBlink(field(q, "recLedBlink").toBool());
    g_appSetting->setRecSoundTip(field(q, "recSoundTip").toBool());
    g_appSetting->setRecWhenStart(field(q, "recWhenStart").toBool());
    g_appSetting->setRecKeepLightOn(field(q, "recKeepLightOn").toBool());
    g_appSetting->setRecBackground(field(q, "recBackground").toBool());
    g_appSetting->setRecFormatIndex(field(q, "recFormatIndex").toInt());
    g_appSetting->setRecQualityIndex(field(q, "recQualityIndex").toInt());
    g_appSetting->setRecGainIndex(field(q, "recGainIndex").toInt());
    g_appSetting->setRecPostIndex(field(q, "recPostIndex").toInt());
    g_appSetting->setRecStorageIndex(field(q, "recStorageIndex").toInt());
    g_appSetting->setRecNoteAheadTime(field(q, "recNoteAheadTime").toInt());
    g_appSetting->setRecTimeCounterFontIndex(field(q, "recTimeCounterFontIndex").toInt());
    g_appSetting->setRecDefaultFolderId(field(q, "recDefaultFolderId").toInt());
    g_appSetting->setPlayPauseWhenEdit(field(q, "playPauseWhenEdit").toBool());
    g_appSetting->setPlayStepIndex(field(q, "playStepIndex").toInt());
    g_appSetting->setPlayAutoPlay(field(q, "playAutoPlay").toBool());
    g_appSetting->setCmDelConfirm(field(q, "cmDelConfirm").toBool());
    g_appSetting->setCmShowTip(field(q, "cmShowTip").toBool());
    g_appSetting->setCmShowHelp(field(q, "cmShowHelp").toString());
    g_appSetting->setCmTimeIndex(field(q, "cmTimeIndex").toInt());
    g_appSetting->setCmDateIndex(field(q, "cmDateIndex").toInt());
    g_appSetting->setCmThemeIndex(field(q, "cmThemeIndex").toInt());
    g_appSetting->setCmPwd(field(q, "cmPwd").toString());
    g_appSetting->setCmPwdQ(field(q, "cmPwdQ").toString());
    g_appSetting->setCmPwdA(field(q, "cmPwdA").toString());
    g_appSetting->setCmSortOrderIndex(field(q, "cmSortOrderIndex").toString());
    g_appSetting->setCmSortByIndex(field(q, "cmSortByIndex").toString());
    g_appSetting->setCmHumanizedTime(field(q, "cmHumanizedTime").toString());
    return true;
}

bool Database::updateSettingRecord() {
    if (!g_appSetting) return false;
    QSqlQuery q(state->db);
    q.prepare("UPDATE setting SET recVibrate=:recVibrate, recLedBlink=:recLedBlink, "
              "recSoundTip=:recSoundTip, recWhenStart=:recWhenStart, "
              "recKeepLightOn=:recKeepLightOn, recBackground=:recBackground, "
              "recFormatIndex=:recFormatIndex, recQualityIndex=:recQualityIndex, "
              "recGainIndex=:recGainIndex, recPostIndex=:recPostIndex, "
              "recStorageIndex=:recStorageIndex, recNoteAheadTime=:recNoteAheadTime, "
              "recTimeCounterFontIndex=:recTimeCounterFontIndex, "
              "recDefaultFolderId=:recDefaultFolderId, "
              "playPauseWhenEdit=:playPauseWhenEdit, playStepIndex=:playStepIndex, "
              "playAutoPlay=:playAutoPlay, cmDelConfirm=:cmDelConfirm, "
              "cmShowTip=:cmShowTip, cmShowHelp=:cmShowHelp, cmTimeIndex=:cmTimeIndex, "
              "cmDateIndex=:cmDateIndex, cmThemeIndex=:cmThemeIndex, cmPwd=:cmPwd, "
              "cmPwdQ=:cmPwdQ, cmPwdA=:cmPwdA, cmSortOrderIndex=:cmSortOrderIndex, "
              "cmSortByIndex=:cmSortByIndex, cmHumanizedTime=:cmHumanizedTime WHERE id=1");
#define BIND(N, S) q.bindValue(":" S, g_appSetting->N());
    BIND(recVibrate, "recVibrate")
    BIND(recLedBlink, "recLedBlink")
    BIND(recSoundTip, "recSoundTip")
    BIND(recWhenStart, "recWhenStart")
    BIND(recKeepLightOn, "recKeepLightOn")
    BIND(recBackground, "recBackground")
    BIND(recFormatIndex, "recFormatIndex")
    BIND(recQualityIndex, "recQualityIndex")
    BIND(recGainIndex, "recGainIndex")
    BIND(recPostIndex, "recPostIndex")
    BIND(recStorageIndex, "recStorageIndex")
    BIND(recNoteAheadTime, "recNoteAheadTime")
    BIND(recTimeCounterFontIndex, "recTimeCounterFontIndex")
    BIND(recDefaultFolderId, "recDefaultFolderId")
    BIND(playPauseWhenEdit, "playPauseWhenEdit")
    BIND(playStepIndex, "playStepIndex")
    BIND(playAutoPlay, "playAutoPlay")
    BIND(cmDelConfirm, "cmDelConfirm")
    BIND(cmShowTip, "cmShowTip")
    BIND(cmShowHelp, "cmShowHelp")
    BIND(cmTimeIndex, "cmTimeIndex")
    BIND(cmDateIndex, "cmDateIndex")
    BIND(cmThemeIndex, "cmThemeIndex")
    BIND(cmPwd, "cmPwd")
    BIND(cmPwdQ, "cmPwdQ")
    BIND(cmPwdA, "cmPwdA")
    BIND(cmSortOrderIndex, "cmSortOrderIndex")
    BIND(cmSortByIndex, "cmSortByIndex")
    BIND(cmHumanizedTime, "cmHumanizedTime")
#undef BIND
    if (q.exec() && q.numRowsAffected() == 0) return createSettingRecord();
    return true;
}

int Database::createBookRecord(const QString& name, const QString& path,
                               qint64 lastPosition, qint64 lastTime,
                               qint64 length, bool flag, const QString& encode) {
    QString enc = encode;
    qint64 len = length;
    if (isEpubPath(path)) {
        enc = "EPUB";
        len = epubLengthOf(path);
        if (len <= 0) len = QFileInfo(path).size();
    }
    QSqlQuery q(state->db);
    q.prepare("INSERT INTO book (name, path, lastPosition, lastTime, length, flag, encode) "
              "VALUES(:name, :path, :lastPosition, :lastTime, :length, :flag, :encode)");
    q.bindValue(":name", name);
    q.bindValue(":path", path);
    q.bindValue(":lastPosition", lastPosition);
    q.bindValue(":lastTime", lastTime);
    q.bindValue(":length", len);
    q.bindValue(":flag", flag);
    q.bindValue(":encode", enc);
    if (!q.exec()) return -1;
    return q.lastInsertId().toInt();
}

bool Database::deleteBookRecord(int id) {
    QSqlQuery q(state->db);
    q.prepare("DELETE FROM book WHERE id=:id");
    q.bindValue(":id", id);
    return q.exec();
}

Book* Database::readBookRecord() {
    QSqlQuery q(state->db);
    if (!q.exec("SELECT * FROM book LIMIT 1") || !q.next()) {
        Book* b = new Book(); b->setId(-1); return b;
    }
    return bookFromQuery(q);
}

Book* Database::readBookRecord(const QString& path) {
    QSqlQuery q(state->db);
    q.prepare("SELECT * FROM book WHERE path=:path");
    q.bindValue(":path", path);
    if (!q.exec() || !q.next()) {
        Book* b = new Book();
        b->setId(-1);
        b->setPath(path);
        b->setEncode(isEpubPath(path) ? "EPUB" : "GBK");
        return b;
    }
    return bookFromQuery(q);
}

int Database::getBookCount() {
    QSqlQuery q(state->db);
    if (!q.exec("SELECT id FROM book")) return 0;
    int count = 0;
    while (q.next()) ++count;
    return count;
}

bool Database::updateBookRecord(Book* b) {
    if (!b) return false;
    QSqlQuery q(state->db);
    q.prepare("UPDATE book SET name=:name, path=:path, lastPosition=:lastPosition, "
              "lastTime=:lastTime, length=:length, flag=:flag, encode=:encode WHERE id=:id");
    q.bindValue(":name", b->name());
    q.bindValue(":path", b->path());
    q.bindValue(":lastPosition", b->lastPosition());
    q.bindValue(":lastTime", b->lastTime());
    q.bindValue(":length", b->length());
    q.bindValue(":flag", b->flag());
    q.bindValue(":encode", isEpubPath(b->path()) ? QString("EPUB") : b->encode());
    q.bindValue(":id", b->id());
    if (q.exec() && q.numRowsAffected() == 0)
        return createBookRecord(b->name(), b->path(), b->lastPosition(), b->lastTime(),
                                b->length(), b->flag(), b->encode()) >= 0;
    return true;
}

void Database::loadBook() {
    populateModel(state->dataModelBook, "SELECT * FROM book ORDER BY name");
}

void Database::loadFavor() {
    populateModel(state->dataModelFavor, "SELECT * FROM book WHERE flag='true' ORDER BY name");
}

void Database::loadRecent(const QString& limit) {
    bool ok = false;
    int n = limit.toInt(&ok);
    if (!ok || n < 1) n = 5;
    if (n > 100) n = 100;
    populateModel(state->dataModelRecent,
                  QString("SELECT * FROM book ORDER BY lastTime DESC limit 0,%1").arg(n));
}

void Database::readDir(const QString& dir) {
    GroupDataModel* model = state->dataModelBook;
    model->clear();
    QDir d(dir);
    if (!d.exists()) return;

    // "up" entry
    QString parent = d.absolutePath();
    while (parent.endsWith('/') && parent.size() > 1) parent.chop(1);
    int slash = parent.lastIndexOf('/');
    if (slash > 0) {
        QVariantMap up;
        up["id"] = -1;
        up["name"] = "..";
        up["path"] = parent.left(slash);
        up["lastPosition"] = 0;
        up["lastTime"] = 0;
        up["length"] = 0;
        up["flag"] = false;
        up["encode"] = "";
        up["dir"] = 0;
        model->insert(up);
    }

    QDirIterator it(d.absolutePath(), QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot,
                    QDirIterator::NoIteratorFlags);
    while (it.hasNext()) {
        it.next();
        QFileInfo fi = it.fileInfo();
        QVariantMap m;
        m["id"] = -1;
        m["name"] = fi.fileName();
        m["path"] = fi.absoluteFilePath();
        m["lastPosition"] = 0;
        m["lastTime"] = 0;
        m["length"] = 0;
        m["flag"] = false;
        m["encode"] = "";
        if (fi.isDir()) {
            m["dir"] = 1;
            model->insert(m);
            continue;
        }
        QString suffix = fi.suffix().toLower();
        if (suffix != "txt" && suffix != "epub") continue;
        m["dir"] = 2;
        m["encode"] = (suffix == "epub") ? "EPUB" : "GBK";
        m["length"] = (suffix == "epub") ? epubLengthOf(fi.absoluteFilePath()) : (qint64)fi.size();
        QSqlQuery q(state->db);
        q.prepare("SELECT * FROM book WHERE path=:path");
        q.bindValue(":path", fi.absoluteFilePath());
        if (q.exec() && q.next()) {
            m["id"] = q.value(0);
            m["name"] = q.value(1);
            m["lastPosition"] = q.value(3);
            m["lastTime"] = q.value(4);
            m["flag"] = q.value(6).toBool();
            if (suffix == "epub" && q.value(5).toLongLong() > 0) m["length"] = q.value(5);
            m["encode"] = q.value(7);
        }
        model->insert(m);
    }
}

bool Database::updateBookFlag(int id, bool flag) {
    QSqlQuery q(state->db);
    q.prepare("UPDATE book SET flag=:flag WHERE id=:id");
    q.bindValue(":flag", flag);
    q.bindValue(":id", id);
    return q.exec();
}

bool Database::updateBookTime(int id, qint64 lastTime) {
    QSqlQuery q(state->db);
    q.prepare("UPDATE book SET lastTime=:lastTime WHERE id=:id");
    q.bindValue(":lastTime", lastTime);
    q.bindValue(":id", id);
    return q.exec();
}
