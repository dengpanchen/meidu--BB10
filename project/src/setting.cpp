#include "qappslibrary.h"

#define SETTING_PROP(Type, Arg, Name) \
    Type Setting::Name() const { return m_##Name; } \
    void Setting::set##Name(Arg v) { if (m_##Name != v) { m_##Name = v; emit Name##Changed(v); } }

Setting::Setting(QObject* parent) : QObject(parent) { reset(); }

void Setting::reset() {
    m_recVibrate = false;
    m_recLedBlink = false;
    m_recSoundTip = false;
    m_recWhenStart = true;
    m_recKeepLightOn = false;
    m_recBackground = false;
    m_recFormatIndex = 0;
    m_recQualityIndex = 0;
    m_recGainIndex = 0;
    m_recPostIndex = 2;
    m_recStorageIndex = 0;
    m_recNoteAheadTime = 1;
    m_recTimeCounterFontIndex = 0;
    m_recDefaultFolderId = 0;
    m_playPauseWhenEdit = false;
    m_playStepIndex = 0;
    m_playAutoPlay = false;
    m_cmDelConfirm = false;
    m_cmShowTip = true;
    m_cmShowHelp = "";
    m_cmTimeIndex = 0;
    m_cmDateIndex = 0;
    m_cmThemeIndex = 0;
    m_cmPwd = "#000000";
    m_cmPwdQ = "#ffffff";
    m_cmPwdA = "";
    m_cmSortOrderIndex = "0";
    m_cmSortByIndex = "0";
    m_cmHumanizedTime = "";
}

SETTING_PROP(bool, bool, recVibrate)
SETTING_PROP(bool, bool, recLedBlink)
SETTING_PROP(bool, bool, recSoundTip)
SETTING_PROP(bool, bool, recWhenStart)
SETTING_PROP(bool, bool, recKeepLightOn)
SETTING_PROP(bool, bool, recBackground)
SETTING_PROP(int, int, recFormatIndex)
SETTING_PROP(int, int, recQualityIndex)
SETTING_PROP(int, int, recGainIndex)
SETTING_PROP(int, int, recPostIndex)
SETTING_PROP(int, int, recStorageIndex)
SETTING_PROP(int, int, recNoteAheadTime)
SETTING_PROP(int, int, recTimeCounterFontIndex)
SETTING_PROP(int, int, recDefaultFolderId)
SETTING_PROP(bool, bool, playPauseWhenEdit)
SETTING_PROP(int, int, playStepIndex)
SETTING_PROP(bool, bool, playAutoPlay)
SETTING_PROP(bool, bool, cmDelConfirm)
SETTING_PROP(bool, bool, cmShowTip)
SETTING_PROP(QString, const QString &, cmShowHelp)
SETTING_PROP(int, int, cmTimeIndex)
SETTING_PROP(int, int, cmDateIndex)
SETTING_PROP(int, int, cmThemeIndex)
SETTING_PROP(QString, const QString &, cmPwd)
SETTING_PROP(QString, const QString &, cmPwdQ)
SETTING_PROP(QString, const QString &, cmPwdA)
SETTING_PROP(QString, const QString &, cmSortOrderIndex)
SETTING_PROP(QString, const QString &, cmSortByIndex)
SETTING_PROP(QString, const QString &, cmHumanizedTime)

#undef SETTING_PROP
