#include "qappslibrary.h"

#define IMPL_PROPERTY(Class, Type, Name) \
    Type Class::Name() const { return m_##Name; } \
    void Class::set##Name(Type v) { if (m_##Name != v) { m_##Name = v; emit Name##Changed(v); } }

#define IMPL_INIT(Class) \
    Class::Class(QObject* parent) : QObject(parent) { init(); } \
    void Class::init()

IMPL_INIT(Book) {
    m_id = -1; m_name.clear(); m_path.clear();
    m_lastPosition = 0; m_lastTime = 0; m_length = 0;
    m_flag = false; m_encode = "GBK"; m_dir = 2;
}
IMPL_PROPERTY(Book, int, id)
IMPL_PROPERTY(Book, QString, name)
IMPL_PROPERTY(Book, QString, path)
IMPL_PROPERTY(Book, qint64, lastPosition)
IMPL_PROPERTY(Book, qint64, lastTime)
IMPL_PROPERTY(Book, qint64, length)
IMPL_PROPERTY(Book, bool, flag)
IMPL_PROPERTY(Book, QString, encode)
IMPL_PROPERTY(Book, int, dir)

IMPL_INIT(Category) {
    m_id = -1; m_name.clear(); m_color = 0; m_size = 0;
    m_voiceCount = 0; m_flag = false; m_hasNew = false;
}
IMPL_PROPERTY(Category, int, id)
IMPL_PROPERTY(Category, QString, name)
IMPL_PROPERTY(Category, int, color)
IMPL_PROPERTY(Category, int, size)
IMPL_PROPERTY(Category, int, voiceCount)
IMPL_PROPERTY(Category, bool, flag)
IMPL_PROPERTY(Category, bool, hasNew)

IMPL_INIT(Note) {
    m_id = -1; m_name.clear(); m_timeStamp = 0; m_flag = false; m_voiceId = -1;
}
IMPL_PROPERTY(Note, int, id)
IMPL_PROPERTY(Note, QString, name)
IMPL_PROPERTY(Note, quint64, timeStamp)
IMPL_PROPERTY(Note, bool, flag)
IMPL_PROPERTY(Note, int, voiceId)

IMPL_INIT(Text) {
    m_id = -1; m_name.clear(); m_path.clear();
    m_lastPosition = 0; m_length = 0; m_flag = false;
}
IMPL_PROPERTY(Text, int, id)
IMPL_PROPERTY(Text, QString, name)
IMPL_PROPERTY(Text, QString, path)
IMPL_PROPERTY(Text, qint64, lastPosition)
IMPL_PROPERTY(Text, qint64, length)
IMPL_PROPERTY(Text, bool, flag)

IMPL_INIT(Voice) {
    m_id = -1; m_title.clear(); m_filePath.clear(); m_format.clear();
    m_categoryId = -1; m_duration = 0; m_size = 0; m_timeStamp = 0;
    m_flag = false; m_noteCount = 0; m_tagCount = 0; m_picCount = 0;
    m_addresser.clear(); m_subject.clear(); m_place.clear(); m_extraInfo.clear();
}
IMPL_PROPERTY(Voice, int, id)
IMPL_PROPERTY(Voice, QString, title)
IMPL_PROPERTY(Voice, QString, filePath)
IMPL_PROPERTY(Voice, QString, format)
IMPL_PROPERTY(Voice, int, categoryId)
IMPL_PROPERTY(Voice, int, duration)
IMPL_PROPERTY(Voice, int, size)
IMPL_PROPERTY(Voice, quint64, timeStamp)
IMPL_PROPERTY(Voice, bool, flag)
IMPL_PROPERTY(Voice, int, noteCount)
IMPL_PROPERTY(Voice, int, tagCount)
IMPL_PROPERTY(Voice, int, picCount)
IMPL_PROPERTY(Voice, QString, addresser)
IMPL_PROPERTY(Voice, QString, subject)
IMPL_PROPERTY(Voice, QString, place)
IMPL_PROPERTY(Voice, QString, extraInfo)

IMPL_INIT(SearchResult) {
    m_name.clear(); m_offset = 0;
}
IMPL_PROPERTY(SearchResult, QString, name)
IMPL_PROPERTY(SearchResult, qint64, offset)

#undef IMPL_INIT
#undef IMPL_PROPERTY
