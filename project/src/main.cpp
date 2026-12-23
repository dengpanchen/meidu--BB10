#include "qappslibrary.h"
#include "database.h"

#include <QDir>
#include <cstdio>
#include <cstdlib>
#include <QLocale>
#include <QTimer>
#include <QTranslator>
#include <bb/cascades/AbstractPane>
#include <bb/cascades/Application>
#include <bb/cascades/Container>
#include <bb/cascades/Label>
#include <bb/cascades/LocaleHandler>
#include <bb/cascades/QmlDocument>
#include <bb/cascades/Page>
#include <bb/cascades/SceneCover>

using namespace bb::cascades;

Setting* g_appSetting = 0;

// QNX runtime does not export __dso_handle; clang emits it for static init guards.
extern "C" void* __dso_handle = 0;

static FILE* g_logData = 0;
static FILE* g_logShared = 0;
static int g_msgCount = 0;

static void logLine(const char* msg) {
    if (g_logData) { std::fprintf(g_logData, "%s\n", msg); std::fflush(g_logData); }
    if (g_logShared) { std::fprintf(g_logShared, "%s\n", msg); std::fflush(g_logShared); }
}

static void logStep(const char* msg) {
    QDir().mkpath("./data");
    if (!g_logData) {
        g_logData = std::fopen("./data/startup.log", "a");
        g_logShared = std::fopen("/accounts/1000/shared/books/readerpro_startup.log", "a");
    }
    logLine(msg);
}

static void qtMsgHandler(QtMsgType type, const char* msg) {
    if (type == QtDebugMsg) return; // skip verbose debug spam
    if (++g_msgCount > 500) return;  // bound log volume on QNX flash
    const char* tag = "WARN: ";
    if (type == QtCriticalMsg) tag = "CRITICAL: ";
    else if (type == QtFatalMsg) tag = "FATAL: ";
    char buf[2048];
    snprintf(buf, sizeof(buf), "%s%s", tag, msg);
    logLine(buf);
    if (type == QtFatalMsg) std::abort();
}

int main(int argc, char** argv) {
    qInstallMsgHandler(qtMsgHandler);
    logStep("=== main entered ===");
    qmlRegisterType<QTimer>("qapps.library", 1, 0, "QTimer");
    qmlRegisterType<Book>("qapps.library", 1, 0, "Book");
    qmlRegisterType<Category>("qapps.library", 1, 0, "Category");
    qmlRegisterType<Note>("qapps.library", 1, 0, "Note");
    qmlRegisterType<Text>("qapps.library", 1, 0, "Text");
    qmlRegisterType<Voice>("qapps.library", 1, 0, "Voice");
    qmlRegisterType<SearchResult>("qapps.library", 1, 0, "SearchResult");
    qmlRegisterType<Setting>("qapps.library", 1, 0, "Setting");
    qmlRegisterType<Feeder>("qapps.library", 1, 0, "Feeder");
    qmlRegisterType<TrackManager>("qapps.library", 1, 0, "TrackManager");
    logStep("qml types registered");

    Application app(argc, argv);
    logStep("Application constructed");

    g_appSetting = new Setting(&app);
    App* ctxApp = new App(&app);
    Database* db = new Database(&app);
    Feeder* feeder = new Feeder(&app);
    TrackManager* trackMgr = new TrackManager(&app);
    logStep("context objects constructed");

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
    logStep("main.qml loaded");
    if (qml->hasErrors()) {
        foreach (const QDeclarativeError& e, qml->errors())
            logLine(("QML ERROR: " + e.toString()).toUtf8().constData());
    }

    QString qmlErrors;
    foreach (const QDeclarativeError& e, qml->errors()) {
        QString line = "QML ERROR: " + e.toString();
        qmlErrors += line + "\n";
        logLine(line.toUtf8().constData());
    }

    AbstractPane* root = qml->createRootObject<AbstractPane>();
    logStep(root ? "root object created" : "root object is NULL");
    if (!root || !qmlErrors.isEmpty()) {
        foreach (const QDeclarativeError& e, qml->errors()) {
            QString line = "QML ERROR: " + e.toString();
            qmlErrors += line + "\n";
            logLine(line.toUtf8().constData());
        }
        Label* errLabel = Label::create()
            .text(qmlErrors.isEmpty() ? QString("root object is NULL") : qmlErrors)
            .multiline(true);
        Container* errBox = Container::create().add(errLabel);
        root = Page::create().content(errBox);
        logStep("showing error screen");
    }
    app.setScene(root);
    logStep("scene set");

    QmlDocument* coverQml = QmlDocument::create("asset:///AppCover.qml").parent(&app);
    coverQml->setContextProperty("_app", ctxApp);
    coverQml->setContextProperty("_db", db);
    coverQml->setContextProperty("_setting", g_appSetting);
    Container* coverContent = coverQml->createRootObject<Container>();
    logStep(coverContent ? "cover content created" : "cover content is NULL");
    if (coverContent) {
        SceneCover* cover = new SceneCover(&app);
        cover->setContent(coverContent);
        app.setCover(cover);
        logStep("cover set");
    }

    logStep("entering exec");
    return Application::exec();
}
