#include "qappslibrary.h"
#include "database.h"

#include <QLocale>
#include <QTranslator>
#include <bb/cascades/AbstractPane>
#include <bb/cascades/Application>
#include <bb/cascades/LocaleHandler>
#include <bb/cascades/QmlDocument>
#include <bb/cascades/SceneCover>

using namespace bb::cascades;

Setting* g_appSetting = 0;

// QNX runtime does not export __dso_handle; clang emits it for static init guards.
extern "C" void* __dso_handle = 0;

int main(int argc, char** argv) {
    qmlRegisterType<Book>("qapps.library", 1, 0, "Book");
    qmlRegisterType<Category>("qapps.library", 1, 0, "Category");
    qmlRegisterType<Note>("qapps.library", 1, 0, "Note");
    qmlRegisterType<Text>("qapps.library", 1, 0, "Text");
    qmlRegisterType<Voice>("qapps.library", 1, 0, "Voice");
    qmlRegisterType<SearchResult>("qapps.library", 1, 0, "SearchResult");
    qmlRegisterType<Setting>("qapps.library", 1, 0, "Setting");
    qmlRegisterType<Feeder>("qapps.library", 1, 0, "Feeder");
    qmlRegisterType<TrackManager>("qapps.library", 1, 0, "TrackManager");

    Application app(argc, argv);

    g_appSetting = new Setting(&app);
    App* ctxApp = new App(&app);
    Database* db = new Database(&app);
    Feeder* feeder = new Feeder(&app);
    TrackManager* trackMgr = new TrackManager(&app);

    QTranslator* translator = new QTranslator(&app);
    QString qm = QString("app/native/qm/Reader10_%1.qm").arg(QLocale().name());
    if (translator->load(qm)) app.installTranslator(translator);
    LocaleHandler* localeHandler = new LocaleHandler(&app);
    QObject::connect(localeHandler, SIGNAL(systemLanguageChanged()),
                     ctxApp, SLOT(onSystemLanguageChanged()));

    QmlDocument* qml = QmlDocument::create("asset:///main.qml").parent(&app);
    qml->setContextProperty("_app", ctxApp);
    qml->setContextProperty("_db", db);
    qml->setContextProperty("_feeder", feeder);
    qml->setContextProperty("_setting", g_appSetting);
    qml->setContextProperty("_trackMgr", trackMgr);
    AbstractPane* root = qml->createRootObject<AbstractPane>();
    app.setScene(root);

    QmlDocument* coverQml = QmlDocument::create("asset:///AppCover.qml").parent(&app);
    coverQml->setContextProperty("_app", ctxApp);
    coverQml->setContextProperty("_db", db);
    coverQml->setContextProperty("_setting", g_appSetting);
    SceneCover* cover = coverQml->createRootObject<SceneCover>();
    if (cover) app.setCover(cover);

    return Application::exec();
}
