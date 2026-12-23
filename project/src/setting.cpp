#include "qappslibrary.h"

#define SETTING_PROP(Type, Arg, Name, SetName) \
    Type Setting::Name() const { return m_##Name; } \
    void Setting::set##SetName(Arg v) { if (m_##Name != v) { m_##Name = v; emit Name##Changed(v); } }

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

SETTING_PROP(bool, bool, recVibrate, RecVibrate)
SETTING_PROP(bool, bool, recLedBlink, RecLedBlink)
SETTING_PROP(bool, bool, recSoundTip, RecSoundTip)
SETTING_PROP(bool, bool, recWhenStart, RecWhenStart)
SETTING_PROP(bool, bool, recKeepLightOn, RecKeepLightOn)
SETTING_PROP(bool, bool, recBackground, RecBackground)
SETTING_PROP(int, int, recFormatIndex, RecFormatIndex)
SETTING_PROP(int, int, recQualityIndex, RecQualityIndex)
SETTING_PROP(int, int, recGainIndex, RecGainIndex)
SETTING_PROP(int, int, recPostIndex, RecPostIndex)
SETTING_PROP(int, int, recStorageIndex, RecStorageIndex)
SETTING_PROP(int, int, recNoteAheadTime, RecNoteAheadTime)
SETTING_PROP(int, int, recTimeCounterFontIndex, RecTimeCounterFontIndex)
SETTING_PROP(int, int, recDefaultFolderId, RecDefaultFolderId)
SETTING_PROP(bool, bool, playPauseWhenEdit, PlayPauseWhenEdit)
SETTING_PROP(int, int, playStepIndex, PlayStepIndex)
SETTING_PROP(bool, bool, playAutoPlay, PlayAutoPlay)
SETTING_PROP(bool, bool, cmDelConfirm, CmDelConfirm)
SETTING_PROP(bool, bool, cmShowTip, CmShowTip)
SETTING_PROP(QString, const QString &, cmShowHelp, CmShowHelp)
SETTING_PROP(int, int, cmTimeIndex, CmTimeIndex)
SETTING_PROP(int, int, cmDateIndex, CmDateIndex)
SETTING_PROP(int, int, cmThemeIndex, CmThemeIndex)
SETTING_PROP(QString, const QString &, cmPwd, CmPwd)
SETTING_PROP(QString, const QString &, cmPwdQ, CmPwdQ)
SETTING_PROP(QString, const QString &, cmPwdA, CmPwdA)
SETTING_PROP(QString, const QString &, cmSortOrderIndex, CmSortOrderIndex)
SETTING_PROP(QString, const QString &, cmSortByIndex, CmSortByIndex)
SETTING_PROP(QString, const QString &, cmHumanizedTime, CmHumanizedTime)

#undef SETTING_PROP
