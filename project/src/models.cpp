#include "qappslibrary.h"

#define IMPL_PROPERTY(Class, Type, Arg, Name, SetName) \
    Type Class::Name() const { return m_##Name; } \
    void Class::set##SetName(Arg v) { if (m_##Name != v) { m_##Name = v; emit Name##Changed(v); } }

#define IMPL_INIT(Class) \
    Class::Class(QObject* parent) : QObject(parent) { init(); } \
    void Class::init()

IMPL_INIT(Book) {
    m_id = -1; m_name.clear(); m_path.clear();
    m_lastPosition = 0; m_lastTime = 0; m_length = 0;
    m_flag = false; m_encode = "GBK"; m_dir = 2;
}
IMPL_PROPERTY(IMPL_PROPERTY(Book, int, int, id, Id)
IMPL_PROPERTY(IMPL_PROPERTY(Book, QString, const QString &, name, Name)
IMPL_PROPERTY(IMPL_PROPERTY(Book, QString, const QString &, path, Path)
IMPL_PROPERTY(IMPL_PROPERTY(Book, qint64, qint64, lastPosition, LastPosition)
IMPL_PROPERTY(IMPL_PROPERTY(Book, qint64, qint64, lastTime, LastTime)
IMPL_PROPERTY(IMPL_PROPERTY(Book, qint64, qint64, length, Length)
IMPL_PROPERTY(IMPL_PROPERTY(Book, bool, bool, flag, Flag)
IMPL_PROPERTY(IMPL_PROPERTY(Book, QString, const QString &, encode, Encode)
IMPL_PROPERTY(IMPL_PROPERTY(Book, int, int, dir, Dir)

IMPL_INIT(Category) {
    m_id = -1; m_name.clear(); m_color = 0; m_size = 0;
    m_voiceCount = 0; m_flag = false; m_hasNew = false;
}
IMPL_PROPERTY(IMPL_PROPERTY(Category, int, int, id, Id)
IMPL_PROPERTY(IMPL_PROPERTY(Category, QString, const QString &, name, Name)
IMPL_PROPERTY(IMPL_PROPERTY(Category, int, int, color, Color)
IMPL_PROPERTY(IMPL_PROPERTY(Category, int, int, size, Size)
IMPL_PROPERTY(IMPL_PROPERTY(Category, int, int, voiceCount, VoiceCount)
IMPL_PROPERTY(IMPL_PROPERTY(Category, bool, bool, flag, Flag)
IMPL_PROPERTY(IMPL_PROPERTY(Category, bool, bool, hasNew, HasNew)

IMPL_INIT(Note) {
    m_id = -1; m_name.clear(); m_timeStamp = 0; m_flag = false; m_voiceId = -1;
}
IMPL_PROPERTY(IMPL_PROPERTY(Note, int, int, id, Id)
IMPL_PROPERTY(IMPL_PROPERTY(Note, QString, const QString &, name, Name)
IMPL_PROPERTY(IMPL_PROPERTY(Note, quint64, quint64, timeStamp, TimeStamp)
IMPL_PROPERTY(IMPL_PROPERTY(Note, bool, bool, flag, Flag)
IMPL_PROPERTY(IMPL_PROPERTY(Note, int, int, voiceId, VoiceId)

IMPL_INIT(Text) {
    m_id = -1; m_name.clear(); m_path.clear();
    m_lastPosition = 0; m_length = 0; m_flag = false;
}
IMPL_PROPERTY(IMPL_PROPERTY(Text, int, int, id, Id)
IMPL_PROPERTY(IMPL_PROPERTY(Text, QString, const QString &, name, Name)
IMPL_PROPERTY(IMPL_PROPERTY(Text, QString, const QString &, path, Path)
IMPL_PROPERTY(IMPL_PROPERTY(Text, qint64, qint64, lastPosition, LastPosition)
IMPL_PROPERTY(IMPL_PROPERTY(Text, qint64, qint64, length, Length)
IMPL_PROPERTY(IMPL_PROPERTY(Text, bool, bool, flag, Flag)

IMPL_INIT(Voice) {
    m_id = -1; m_title.clear(); m_filePath.clear(); m_format.clear();
    m_categoryId = -1; m_duration = 0; m_size = 0; m_timeStamp = 0;
    m_flag = false; m_noteCount = 0; m_tagCount = 0; m_picCount = 0;
    m_addresser.clear(); m_subject.clear(); m_place.clear(); m_extraInfo.clear();
}
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, id, Id)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, title, Title)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, filePath, FilePath)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, format, Format)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, categoryId, CategoryId)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, duration, Duration)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, size, Size)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, quint64, quint64, timeStamp, TimeStamp)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, bool, bool, flag, Flag)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, noteCount, NoteCount)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, tagCount, TagCount)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, int, int, picCount, PicCount)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, addresser, Addresser)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, subject, Subject)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, place, Place)
IMPL_PROPERTY(IMPL_PROPERTY(Voice, QString, const QString &, extraInfo, ExtraInfo)

IMPL_INIT(SearchResult) {
    m_name.clear(); m_offset = 0;
}
IMPL_PROPERTY(IMPL_PROPERTY(SearchResult, QString, const QString &, name, Name)
IMPL_PROPERTY(IMPL_PROPERTY(SearchResult, qint64, qint64, offset, Offset)

#undef IMPL_INIT
#undef IMPL_PROPERTY
