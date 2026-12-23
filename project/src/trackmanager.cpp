#include "qappslibrary.h"

TrackManager::TrackManager(QObject* parent)
    : QObject(parent), m_model(new bb::cascades::GroupDataModel(this)), m_hasTracks(false) {
    m_model->setGrouping(bb::cascades::ItemGrouping::None);
}

bb::cascades::GroupDataModel* TrackManager::model() const { return m_model; }
bool TrackManager::hasRecordedTracks() const { return m_hasTracks; }

void TrackManager::clearAllTracks() {
    m_model->clear();
    if (m_hasTracks) { m_hasTracks = false; emit hasRecordedTracksChanged(); }
}

void TrackManager::clearTrack(const QString&) {
    clearAllTracks();
}

void TrackManager::update() {}

QUrl TrackManager::nextTrackUrl() const { return QUrl(); }
