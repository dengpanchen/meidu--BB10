#include "qappslibrary.h"

#define SETTING_PROP(Type, Name) \
    Type Setting::Name() const { return m_##Name; } \
    void Setting::set##Name(Type v) { if (m_##Name != v) { m_##Name = v; emit Name##Changed(v); } }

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

SETTING_PROP(bool, recVibrate)
SETTING_PROP(bool, recLedBlink)
SETTING_PROP(bool, recSoundTip)
SETTING_PROP(bool, recWhenStart)
SETTING_PROP(bool, recKeepLightOn)
SETTING_PROP(bool, recBackground)
SETTING_PROP(int, recFormatIndex)
SETTING_PROP(int, recQualityIndex)
SETTING_PROP(int, recGainIndex)
SETTING_PROP(int, recPostIndex)
SETTING_PROP(int, recStorageIndex)
SETTING_PROP(int, recNoteAheadTime)
SETTING_PROP(int, recTimeCounterFontIndex)
SETTING_PROP(int, recDefaultFolderId)
SETTING_PROP(bool, playPauseWhenEdit)
SETTING_PROP(int, playStepIndex)
SETTING_PROP(bool, playAutoPlay)
SETTING_PROP(bool, cmDelConfirm)
SETTING_PROP(bool, cmShowTip)
SETTING_PROP(QString, cmShowHelp)
SETTING_PROP(int, cmTimeIndex)
SETTING_PROP(int, cmDateIndex)
SETTING_PROP(int, cmThemeIndex)
SETTING_PROP(QString, cmPwd)
SETTING_PROP(QString, cmPwdQ)
SETTING_PROP(QString, cmPwdA)
SETTING_PROP(QString, cmSortOrderIndex)
SETTING_PROP(QString, cmSortByIndex)
SETTING_PROP(QString, cmHumanizedTime)

#undef SETTING_PROP
