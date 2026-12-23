#include "qappslibrary.h"

#define IMPL_PROPERTY(Class, Type, Name, SetName) \
    Type Class::Name() const { return m_##Name; } \
    void Class::set##SetName(Type v) { if (m_##Name != v) { m_##Name = v; emit Name##Changed(v); } }

#define IMPL_INIT(Class) \
    Class::Class(QObject* parent) : QObject(parent) { init(); } \
    void Class::init()

IMPL_INIT(Book) {
    m_id = -1; m_name.clear(); m_path.clear();
    m_lastPosition = 0; m_lastTime = 0; m_length = 0;
    m_flag = false; m_encode = "GBK"; m_dir = 2;
}
IMPL_PROPERTY(Book, int, id, Id)
IMPL_PROPERTY(Book, QString, name, Name)
IMPL_PROPERTY(Book, QString, path, Path)
IMPL_PROPERTY(Book, qint64, lastPosition, LastPosition)
IMPL_PROPERTY(Book, qint64, lastTime, LastTime)
IMPL_PROPERTY(Book, qint64, length, Length)
IMPL_PROPERTY(Book, bool, flag, Flag)
IMPL_PROPERTY(Book, QString, encode, Encode)
IMPL_PROPERTY(Book, int, dir, Dir)

IMPL_INIT(Category) {
    m_id = -1; m_name.clear(); m_color = 0; m_size = 0;
    m_voiceCount = 0; m_flag = false; m_hasNew = false;
}
IMPL_PROPERTY(Category, int, id, Id)
IMPL_PROPERTY(Category, QString, name, Name)
IMPL_PROPERTY(Category, int, color, Color)
IMPL_PROPERTY(Category, int, size, Size)
IMPL_PROPERTY(Category, int, voiceCount, VoiceCount)
IMPL_PROPERTY(Category, bool, flag, Flag)
IMPL_PROPERTY(Category, bool, hasNew, HasNew)

IMPL_INIT(Note) {
    m_id = -1; m_name.clear(); m_timeStamp = 0; m_flag = false; m_voiceId = -1;
}
IMPL_PROPERTY(Note, int, id, Id)
IMPL_PROPERTY(Note, QString, name, Name)
IMPL_PROPERTY(Note, quint64, timeStamp, TimeStamp)
IMPL_PROPERTY(Note, bool, flag, Flag)
IMPL_PROPERTY(Note, int, voiceId, VoiceId)

IMPL_INIT(Text) {
    m_id = -1; m_name.clear(); m_path.clear();
    m_lastPosition = 0; m_length = 0; m_flag = false;
}
IMPL_PROPERTY(Text, int, id, Id)
IMPL_PROPERTY(Text, QString, name, Name)
IMPL_PROPERTY(Text, QString, path, Path)
IMPL_PROPERTY(Text, qint64, lastPosition, LastPosition)
IMPL_PROPERTY(Text, qint64, length, Length)
IMPL_PROPERTY(Text, bool, flag, Flag)

IMPL_INIT(Voice) {
    m_id = -1; m_title.clear(); m_filePath.clear(); m_format.clear();
    m_categoryId = -1; m_duration = 0; m_size = 0; m_timeStamp = 0;
    m_flag = false; m_noteCount = 0; m_tagCount = 0; m_picCount = 0;
    m_addresser.clear(); m_subject.clear(); m_place.clear(); m_extraInfo.clear();
}
IMPL_PROPERTY(Voice, int, id, Id)
IMPL_PROPERTY(Voice, QString, title, Title)
IMPL_PROPERTY(Voice, QString, filePath, FilePath)
IMPL_PROPERTY(Voice, QString, format, Format)
IMPL_PROPERTY(Voice, int, categoryId, CategoryId)
IMPL_PROPERTY(Voice, int, duration, Duration)
IMPL_PROPERTY(Voice, int, size, Size)
IMPL_PROPERTY(Voice, quint64, timeStamp, TimeStamp)
IMPL_PROPERTY(Voice, bool, flag, Flag)
IMPL_PROPERTY(Voice, int, noteCount, NoteCount)
IMPL_PROPERTY(Voice, int, tagCount, TagCount)
IMPL_PROPERTY(Voice, int, picCount, PicCount)
IMPL_PROPERTY(Voice, QString, addresser, Addresser)
IMPL_PROPERTY(Voice, QString, subject, Subject)
IMPL_PROPERTY(Voice, QString, place, Place)
IMPL_PROPERTY(Voice, QString, extraInfo, ExtraInfo)

IMPL_INIT(SearchResult) {
    m_name.clear(); m_offset = 0;
}
IMPL_PROPERTY(SearchResult, QString, name, Name)
IMPL_PROPERTY(SearchResult, qint64, offset, Offset)

#undef IMPL_INIT
#undef IMPL_PROPERTY
