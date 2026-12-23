/*
 * Reconstructed API declarations for qapps.library 1.0
 * Derived from Qt moc meta-object strings in Reader10.so (not original source).
 * Build against BB10 Cascades SDK (armle-v7, Qt 4.8) to reimplement native logic.
 */
#ifndef QAPSLIBRARY_H
#define QAPSLIBRARY_H

#include <QObject>
#include <QString>
#include <QByteArray>
#include <QVariant>
#include <QMap>
#include <QUrl>
#include <bb/cascades/DataModel>
#include <bb/cascades/GroupDataModel>
#include <bb/cascades/Color>

class Book : public QObject {
    Q_OBJECT
    Q_PROPERTY(int id READ id WRITE setId NOTIFY idChanged)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(QString path READ path WRITE setPath NOTIFY pathChanged)
    Q_PROPERTY(qint64 lastPosition READ lastPosition WRITE setLastPosition NOTIFY lastPositionChanged)
    Q_PROPERTY(qint64 lastTime READ lastTime WRITE setLastTime NOTIFY lastTimeChanged)
    Q_PROPERTY(qint64 length READ length WRITE setLength NOTIFY lengthChanged)
    Q_PROPERTY(bool flag READ flag WRITE setFlag NOTIFY flagChanged)
    Q_PROPERTY(QString encode READ encode WRITE setEncode NOTIFY encodeChanged)
    Q_PROPERTY(int dir READ dir WRITE setDir NOTIFY dirChanged)
public:
    explicit Book(QObject *parent = 0);
    Q_INVOKABLE void init();
    int id() const; QString name() const; QString path() const;
    qint64 lastPosition() const; qint64 lastTime() const; qint64 length() const;
    bool flag() const; QString encode() const; int dir() const;
public slots:
    void setId(int); void setName(const QString &); void setPath(const QString &);
    void setLastPosition(qint64); void setLastTime(qint64); void setLength(qint64);
    void setFlag(bool); void setEncode(const QString &); void setDir(int);
signals:
    void idChanged(int); void nameChanged(const QString &); void pathChanged(const QString &);
    void lastPositionChanged(qint64); void lastTimeChanged(qint64); void lengthChanged(qint64);
    void flagChanged(bool); void encodeChanged(const QString &); void dirChanged(int);
private:
    int m_id; QString m_name; QString m_path;
    qint64 m_lastPosition; qint64 m_lastTime; qint64 m_length;
    bool m_flag; QString m_encode; int m_dir;
};

class Category : public QObject {
    Q_OBJECT
    Q_PROPERTY(int id READ id WRITE setId NOTIFY idChanged)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(int color READ color WRITE setColor NOTIFY colorChanged)
    Q_PROPERTY(int size READ size WRITE setSize NOTIFY sizeChanged)
    Q_PROPERTY(int voiceCount READ voiceCount WRITE setVoiceCount NOTIFY voiceCountChanged)
    Q_PROPERTY(bool flag READ flag WRITE setFlag NOTIFY flagChanged)
    Q_PROPERTY(bool hasNew READ hasNew WRITE setHasNew NOTIFY hasNewChanged)
public:
    explicit Category(QObject *parent = 0);
    Q_INVOKABLE void init();
    int id() const; QString name() const; int color() const; int size() const;
    int voiceCount() const; bool flag() const; bool hasNew() const;
public slots:
    void setId(int); void setName(const QString &); void setColor(int);
    void setSize(int); void setVoiceCount(int); void setFlag(bool); void setHasNew(bool);
signals:
    void idChanged(int); void nameChanged(const QString &); void colorChanged(int);
    void sizeChanged(int); void voiceCountChanged(int); void flagChanged(bool); void hasNewChanged(bool);
private:
    int m_id; QString m_name; int m_color; int m_size;
    int m_voiceCount; bool m_flag; bool m_hasNew;
};

class Note : public QObject {
    Q_OBJECT
    Q_PROPERTY(int id READ id WRITE setId NOTIFY idChanged)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(quint64 timeStamp READ timeStamp WRITE setTimeStamp NOTIFY timeStampChanged)
    Q_PROPERTY(bool flag READ flag WRITE setFlag NOTIFY flagChanged)
    Q_PROPERTY(int voiceId READ voiceId WRITE setVoiceId NOTIFY voiceIdChanged)
public:
    explicit Note(QObject *parent = 0);
    Q_INVOKABLE void init();
    int id() const; QString name() const; quint64 timeStamp() const;
    bool flag() const; int voiceId() const;
public slots:
    void setId(int); void setName(const QString &); void setTimeStamp(quint64);
    void setFlag(bool); void setVoiceId(int);
signals:
    void idChanged(int); void nameChanged(const QString &); void timeStampChanged(quint64);
    void flagChanged(bool); void voiceIdChanged(int);
private:
    int m_id; QString m_name; quint64 m_timeStamp; bool m_flag; int m_voiceId;
};

class Text : public QObject {
    Q_OBJECT
    Q_PROPERTY(int id READ id WRITE setId NOTIFY idChanged)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(QString path READ path WRITE setPath NOTIFY pathChanged)
    Q_PROPERTY(qint64 lastPosition READ lastPosition WRITE setLastPosition NOTIFY lastPositionChanged)
    Q_PROPERTY(qint64 length READ length WRITE setLength NOTIFY lengthChanged)
    Q_PROPERTY(bool flag READ flag WRITE setFlag NOTIFY flagChanged)
public:
    explicit Text(QObject *parent = 0);
    Q_INVOKABLE void init();
    int id() const; QString name() const; QString path() const;
    qint64 lastPosition() const; qint64 length() const; bool flag() const;
public slots:
    void setId(int); void setName(const QString &); void setPath(const QString &);
    void setLastPosition(qint64); void setLength(qint64); void setFlag(bool);
signals:
    void idChanged(int); void nameChanged(const QString &); void pathChanged(const QString &);
    void lastPositionChanged(qint64); void lengthChanged(qint64); void flagChanged(bool);
private:
    int m_id; QString m_name; QString m_path;
    qint64 m_lastPosition; qint64 m_length; bool m_flag;
};

class Voice : public QObject {
    Q_OBJECT
    Q_PROPERTY(int id READ id WRITE setId NOTIFY idChanged)
    Q_PROPERTY(QString title READ title WRITE setTitle NOTIFY titleChanged)
    Q_PROPERTY(QString filePath READ filePath WRITE setFilePath NOTIFY filePathChanged)
    Q_PROPERTY(QString format READ format WRITE setFormat NOTIFY formatChanged)
    Q_PROPERTY(int categoryId READ categoryId WRITE setCategoryId NOTIFY categoryIdChanged)
    Q_PROPERTY(int duration READ duration WRITE setDuration NOTIFY durationChanged)
    Q_PROPERTY(int size READ size WRITE setSize NOTIFY sizeChanged)
    Q_PROPERTY(quint64 timeStamp READ timeStamp WRITE setTimeStamp NOTIFY timeStampChanged)
    Q_PROPERTY(bool flag READ flag WRITE setFlag NOTIFY flagChanged)
    Q_PROPERTY(int noteCount READ noteCount WRITE setNoteCount NOTIFY noteCountChanged)
    Q_PROPERTY(int tagCount READ tagCount WRITE setTagCount NOTIFY tagCountChanged)
    Q_PROPERTY(int picCount READ picCount WRITE setPicCount NOTIFY picCountChanged)
    Q_PROPERTY(QString addresser READ addresser WRITE setAddresser NOTIFY addresserChanged)
    Q_PROPERTY(QString subject READ subject WRITE setSubject NOTIFY subjectChanged)
    Q_PROPERTY(QString place READ place WRITE setPlace NOTIFY placeChanged)
    Q_PROPERTY(QString extraInfo READ extraInfo WRITE setExtraInfo NOTIFY extraInfoChanged)
public:
    explicit Voice(QObject *parent = 0);
    Q_INVOKABLE void init();
    int id() const; QString title() const; QString filePath() const; QString format() const;
    int categoryId() const; int duration() const; int size() const; quint64 timeStamp() const;
    bool flag() const; int noteCount() const; int tagCount() const; int picCount() const;
    QString addresser() const; QString subject() const; QString place() const; QString extraInfo() const;
public slots:
    void setId(int); void setTitle(const QString &); void setFilePath(const QString &);
    void setFormat(const QString &); void setCategoryId(int); void setDuration(int);
    void setSize(int); void setTimeStamp(quint64); void setFlag(bool);
    void setNoteCount(int); void setTagCount(int); void setPicCount(int);
    void setAddresser(const QString &); void setSubject(const QString &);
    void setPlace(const QString &); void setExtraInfo(const QString &);
signals:
    void idChanged(int); void titleChanged(const QString &); void filePathChanged(const QString &);
    void formatChanged(const QString &); void categoryIdChanged(int); void durationChanged(int);
    void sizeChanged(int); void timeStampChanged(quint64); void flagChanged(bool);
    void noteCountChanged(int); void tagCountChanged(int); void picCountChanged(int);
    void addresserChanged(const QString &); void subjectChanged(const QString &);
    void placeChanged(const QString &); void extraInfoChanged(const QString &);
private:
    int m_id; QString m_title; QString m_filePath; QString m_format;
    int m_categoryId; int m_duration; int m_size; quint64 m_timeStamp;
    bool m_flag; int m_noteCount; int m_tagCount; int m_picCount;
    QString m_addresser; QString m_subject; QString m_place; QString m_extraInfo;
};

class SearchResult : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged)
    Q_PROPERTY(qint64 offset READ offset WRITE setOffset NOTIFY offsetChanged)
public:
    explicit SearchResult(QObject *parent = 0);
    Q_INVOKABLE void init();
    QString name() const; qint64 offset() const;
public slots:
    void setName(const QString &); void setOffset(qint64);
signals:
    void nameChanged(const QString &); void offsetChanged(qint64);
private:
    QString m_name; qint64 m_offset;
};

class Setting : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool recVibrate READ recVibrate WRITE setRecVibrate NOTIFY recVibrateChanged)
    Q_PROPERTY(bool recLedBlink READ recLedBlink WRITE setRecLedBlink NOTIFY recLedBlinkChanged)
    Q_PROPERTY(bool recSoundTip READ recSoundTip WRITE setRecSoundTip NOTIFY recSoundTipChanged)
    Q_PROPERTY(bool recWhenStart READ recWhenStart WRITE setRecWhenStart NOTIFY recWhenStartChanged)
    Q_PROPERTY(bool recKeepLightOn READ recKeepLightOn WRITE setRecKeepLightOn NOTIFY recKeepLightOnChanged)
    Q_PROPERTY(bool recBackground READ recBackground WRITE setRecBackground NOTIFY recBackgroundChanged)
    Q_PROPERTY(int recFormatIndex READ recFormatIndex WRITE setRecFormatIndex NOTIFY recFormatIndexChanged)
    Q_PROPERTY(int recQualityIndex READ recQualityIndex WRITE setRecQualityIndex NOTIFY recQualityIndexChanged)
    Q_PROPERTY(int recGainIndex READ recGainIndex WRITE setRecGainIndex NOTIFY recGainIndexChanged)
    Q_PROPERTY(int recPostIndex READ recPostIndex WRITE setRecPostIndex NOTIFY recPostIndexChanged)
    Q_PROPERTY(int recStorageIndex READ recStorageIndex WRITE setRecStorageIndex NOTIFY recStorageIndexChanged)
    Q_PROPERTY(int recNoteAheadTime READ recNoteAheadTime WRITE setRecNoteAheadTime NOTIFY recNoteAheadTimeChanged)
    Q_PROPERTY(int recTimeCounterFontIndex READ recTimeCounterFontIndex WRITE setRecTimeCounterFontIndex NOTIFY recTimeCounterFontIndexChanged)
    Q_PROPERTY(int recDefaultFolderId READ recDefaultFolderId WRITE setRecDefaultFolderId NOTIFY recDefaultFolderIdChanged)
    Q_PROPERTY(bool playPauseWhenEdit READ playPauseWhenEdit WRITE setPlayPauseWhenEdit NOTIFY playPauseWhenEditChanged)
    Q_PROPERTY(int playStepIndex READ playStepIndex WRITE setPlayStepIndex NOTIFY playStepIndexChanged)
    Q_PROPERTY(bool playAutoPlay READ playAutoPlay WRITE setPlayAutoPlay NOTIFY playAutoPlayChanged)
    Q_PROPERTY(bool cmDelConfirm READ cmDelConfirm WRITE setCmDelConfirm NOTIFY cmDelConfirmChanged)
    Q_PROPERTY(bool cmShowTip READ cmShowTip WRITE setCmShowTip NOTIFY cmShowTipChanged)
    Q_PROPERTY(QString cmShowHelp READ cmShowHelp WRITE setCmShowHelp NOTIFY cmShowHelpChanged)
    Q_PROPERTY(int cmTimeIndex READ cmTimeIndex WRITE setCmTimeIndex NOTIFY cmTimeIndexChanged)
    Q_PROPERTY(int cmDateIndex READ cmDateIndex WRITE setCmDateIndex NOTIFY cmDateIndexChanged)
    Q_PROPERTY(int cmThemeIndex READ cmThemeIndex WRITE setCmThemeIndex NOTIFY cmThemeIndexChanged)
    Q_PROPERTY(QString cmPwd READ cmPwd WRITE setCmPwd NOTIFY cmPwdChanged)
    Q_PROPERTY(QString cmPwdQ READ cmPwdQ WRITE setCmPwdQ NOTIFY cmPwdQChanged)
    Q_PROPERTY(QString cmPwdA READ cmPwdA WRITE setCmPwdA NOTIFY cmPwdAChanged)
    Q_PROPERTY(QString cmSortOrderIndex READ cmSortOrderIndex WRITE setCmSortOrderIndex NOTIFY cmSortOrderIndexChanged)
    Q_PROPERTY(QString cmSortByIndex READ cmSortByIndex WRITE setCmSortByIndex NOTIFY cmSortByIndexChanged)
    Q_PROPERTY(QString cmHumanizedTime READ cmHumanizedTime WRITE setCmHumanizedTime NOTIFY cmHumanizedTimeChanged)
public:
    explicit Setting(QObject *parent = 0);
    Q_INVOKABLE void reset();

    bool recVibrate() const; bool recLedBlink() const; bool recSoundTip() const;
    bool recWhenStart() const; bool recKeepLightOn() const; bool recBackground() const;
    int recFormatIndex() const; int recQualityIndex() const; int recGainIndex() const;
    int recPostIndex() const; int recStorageIndex() const; int recNoteAheadTime() const;
    int recTimeCounterFontIndex() const; int recDefaultFolderId() const;
    bool playPauseWhenEdit() const; int playStepIndex() const; bool playAutoPlay() const;
    bool cmDelConfirm() const; bool cmShowTip() const; QString cmShowHelp() const;
    int cmTimeIndex() const; int cmDateIndex() const; int cmThemeIndex() const;
    QString cmPwd() const; QString cmPwdQ() const; QString cmPwdA() const;
    QString cmSortOrderIndex() const; QString cmSortByIndex() const; QString cmHumanizedTime() const;

public slots:
    void setRecVibrate(bool); void setRecLedBlink(bool); void setRecSoundTip(bool);
    void setRecWhenStart(bool); void setRecKeepLightOn(bool); void setRecBackground(bool);
    void setRecFormatIndex(int); void setRecQualityIndex(int); void setRecGainIndex(int);
    void setRecPostIndex(int); void setRecStorageIndex(int); void setRecNoteAheadTime(int);
    void setRecTimeCounterFontIndex(int); void setRecDefaultFolderId(int);
    void setPlayPauseWhenEdit(bool); void setPlayStepIndex(int); void setPlayAutoPlay(bool);
    void setCmDelConfirm(bool); void setCmShowTip(bool); void setCmShowHelp(const QString &);
    void setCmTimeIndex(int); void setCmDateIndex(int); void setCmThemeIndex(int);
    void setCmPwd(const QString &); void setCmPwdQ(const QString &); void setCmPwdA(const QString &);
    void setCmSortOrderIndex(const QString &); void setCmSortByIndex(const QString &);
    void setCmHumanizedTime(const QString &);

signals:
    void recVibrateChanged(bool); void recLedBlinkChanged(bool); void recSoundTipChanged(bool);
    void recWhenStartChanged(bool); void recKeepLightOnChanged(bool); void recBackgroundChanged(bool);
    void recFormatIndexChanged(int); void recQualityIndexChanged(int); void recGainIndexChanged(int);
    void recPostIndexChanged(int); void recStorageIndexChanged(int); void recNoteAheadTimeChanged(int);
    void recTimeCounterFontIndexChanged(int); void recDefaultFolderIdChanged(int);
    void playPauseWhenEditChanged(bool); void playStepIndexChanged(int); void playAutoPlayChanged(bool);
    void cmDelConfirmChanged(bool); void cmShowTipChanged(bool); void cmShowHelpChanged(const QString &);
    void cmTimeIndexChanged(int); void cmDateIndexChanged(int); void cmThemeIndexChanged(int);
    void cmPwdChanged(const QString &); void cmPwdQChanged(const QString &); void cmPwdAChanged(const QString &);
    void cmSortOrderIndexChanged(const QString &); void cmSortByIndexChanged(const QString &);
    void cmHumanizedTimeChanged(const QString &);
private:
    bool m_recVibrate; bool m_recLedBlink; bool m_recSoundTip;
    bool m_recWhenStart; bool m_recKeepLightOn; bool m_recBackground;
    int m_recFormatIndex; int m_recQualityIndex; int m_recGainIndex;
    int m_recPostIndex; int m_recStorageIndex; int m_recNoteAheadTime;
    int m_recTimeCounterFontIndex; int m_recDefaultFolderId;
    bool m_playPauseWhenEdit; int m_playStepIndex; bool m_playAutoPlay;
    bool m_cmDelConfirm; bool m_cmShowTip; QString m_cmShowHelp;
    int m_cmTimeIndex; int m_cmDateIndex; int m_cmThemeIndex;
    QString m_cmPwd; QString m_cmPwdQ; QString m_cmPwdA;
    QString m_cmSortOrderIndex; QString m_cmSortByIndex; QString m_cmHumanizedTime;
};

class Feeder : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString encode READ encode WRITE setEncode NOTIFY newEncode)
    Q_PROPERTY(bb::cascades::DataModel* dataModelText READ dataModelText CONSTANT)
    Q_PROPERTY(bb::cascades::DataModel* dataModelSearchResult READ dataModelSearchResult CONSTANT)
    Q_PROPERTY(bb::cascades::DataModel* dataModelChapterResult READ dataModelChapterResult CONSTANT)
public:
    explicit Feeder(QObject *parent = 0);
    Q_INVOKABLE void init();
    Q_INVOKABLE bool openBook(Book *pBook);
    Q_INVOKABLE bool isStart();
    Q_INVOKABLE bool isEnd();
    Q_INVOKABLE void loadNext();
    Q_INVOKABLE void loadPrev();
    Q_INVOKABLE void jumpTo(qint64 newPosition);
    Q_INVOKABLE void clear();
    Q_INVOKABLE void setEncode(const QString &newEncode);
    Q_INVOKABLE void search(const QString &searchWord);
    Q_INVOKABLE void searchChapter(const QString &searchWord);
    Q_INVOKABLE QString getSampleText(const QString &encode);
    QString encode() const;
    bb::cascades::DataModel *dataModelText() const;
    bb::cascades::DataModel *dataModelSearchResult() const;
    bb::cascades::DataModel *dataModelChapterResult() const;
signals:
    void newPosition(qint64);
    void newEncode(const QString &);
};

class App : public QObject {
    Q_OBJECT
public:
    explicit App(QObject *parent = 0);
    Q_INVOKABLE int getScreenWidth() const;
    Q_INVOKABLE int getScreenHeight() const;
    Q_INVOKABLE bool deleteFile(const QString &filePath);
    Q_INVOKABLE QString toEncode(const QString &) const;
    Q_INVOKABLE QString encodeQString(const QString &) const;
    Q_INVOKABLE QString toTimeString(quint64 ms, const QString &format) const;
    Q_INVOKABLE quint32 getFileSize(const QString &filePath) const;
    Q_INVOKABLE QString getColor(int color) const;
    Q_INVOKABLE bool copyText(const QByteArray &text);
    Q_INVOKABLE QString RecPath() const;
    Q_INVOKABLE QString parseParentId(const QString &) const;
    Q_INVOKABLE QString parseParentPathOfParent(const QString &) const;
public slots:
    void onSystemLanguageChanged();
signals:
    void systemLanguageChanged();
};

class TrackManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(bb::cascades::GroupDataModel* model READ model CONSTANT)
    Q_PROPERTY(bool hasRecordedTracks READ hasRecordedTracks NOTIFY hasRecordedTracksChanged)
public:
    explicit TrackManager(QObject *parent = 0);
    bb::cascades::GroupDataModel *model() const;
    bool hasRecordedTracks() const;
public slots:
    void clearAllTracks();
    void clearTrack(const QString &trackName);
    void update();
    QUrl nextTrackUrl() const;
signals:
    void hasRecordedTracksChanged();
private:
    bb::cascades::GroupDataModel *m_model;
    bool m_hasTracks;
};

/* Context property "_db": SQL data access + GroupDataModel providers */
class Database : public QObject {
    Q_OBJECT
    Q_PROPERTY(bb::cascades::DataModel* dataModelCategory READ dataModelCategory CONSTANT)
    Q_PROPERTY(bb::cascades::DataModel* dataModelNote READ dataModelNote CONSTANT)
    Q_PROPERTY(bb::cascades::DataModel* dataModelBook READ dataModelBook CONSTANT)
    Q_PROPERTY(bb::cascades::DataModel* dataModelFavor READ dataModelFavor CONSTANT)
    Q_PROPERTY(bb::cascades::DataModel* dataModelRecent READ dataModelRecent CONSTANT)
public:
    explicit Database(QObject *parent = 0);
    Q_INVOKABLE bool createDatabase();
    Q_INVOKABLE bool createSettingTable();
    Q_INVOKABLE bool dropSettingTable();
    Q_INVOKABLE bool createSettingRecord();
    Q_INVOKABLE bool readSettingRecord();
    Q_INVOKABLE bool updateSettingRecord();
    Q_INVOKABLE bool createBookTable();
    Q_INVOKABLE bool dropBookTable();
    Q_INVOKABLE int createBookRecord(const QString &name, const QString &path,
                                     qint64 lastPosition, qint64 lastTime,
                                     qint64 length, bool flag, const QString &encode);
    Q_INVOKABLE bool deleteBookRecord(int id);
    Q_INVOKABLE Book* readBookRecord();
    Q_INVOKABLE Book* readBookRecord(const QString &path);
    Q_INVOKABLE int getBookCount();
    Q_INVOKABLE bool updateBookRecord(Book *pBook);
    Q_INVOKABLE void loadBook();
    Q_INVOKABLE void loadFavor();
    Q_INVOKABLE void loadRecent(const QString &limit);
    Q_INVOKABLE bool updateBookFlag(int id, bool flag);
    Q_INVOKABLE bool updateBookTime(int id, qint64 lastTime);
    Q_INVOKABLE void readDir(const QString &dir);
    bb::cascades::DataModel *dataModelCategory() const;
    bb::cascades::DataModel *dataModelNote() const;
    bb::cascades::DataModel *dataModelBook() const;
    bb::cascades::DataModel *dataModelFavor() const;
    bb::cascades::DataModel *dataModelRecent() const;
};

#endif // QAPSLIBRARY_H
