#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QStandardPaths>

#include "core.h"
#include "qml_core.h"
#include "platform.h"
#include "qml_notifier.h"
#include "qt_network_provider.h"

#if PLATFORM_WINDOWS
#include "Win32PlatformUtils.h"
#include "Win32SecureStorageProvider.h"
#elif PLATFORM_MACOS
#include "macos_platform_utils.h"
#include "macos_secure_storage_provider.h"
#else
#include "linux_platform_utils.h"
#include "linux_secure_storage_provider.h"
#endif

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("Amqhi"));
    QCoreApplication::setApplicationName(QStringLiteral("Cloud"));

    const QString app_support_path = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);

    QQmlApplicationEngine engine;
    QmlCore* qmlCore = nullptr;

#if PLATFORM_WINDOWS
    auto core = std::make_unique<Core>(
    app_support_path.toStdString(),
    std::make_unique<QtNetworkProvider>(),
    std::make_unique<Win32SecureStorageProvider>(app_support_path.toStdString()),
    std::make_unique<QmlNotifier>(),
    std::make_unique<Win32PlatformUtils>());
    core->initialize();
    qmlCore = new QmlCore(std::move(core), &app);
#elif PLATFORM_MACOS
    auto core = std::make_unique<Core>(
    app_support_path.toStdString(),
    std::make_unique<QtNetworkProvider>(),
    std::make_unique<MacosSecureStorageProvider>(),
    std::make_unique<QmlNotifier>(),
    std::make_unique<MacosPlatformUtils>());
    core->initialize();
    qmlCore = new QmlCore(std::move(core), &app);
#else
    auto core = std::make_unique<Core>(
    app_support_path.toStdString(),
    std::make_unique<QtNetworkProvider>(),
    std::make_unique<LinuxSecureStorageProvider>(),
    std::make_unique<QmlNotifier>(),
    std::make_unique<LinuxPlatformUtils>());
    core->initialize();
    qmlCore = new QmlCore(std::move(core), &app);
#endif

    dynamic_cast<QmlNotifier&>(qmlCore->getInstance().notifier()).registerToQmlContext(engine.rootContext());
    engine.rootContext()->setContextProperty(QStringLiteral("core"), qmlCore);
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [](QObject* object, const QUrl&) {
            // if (!object)
            //     return;
            // static bool initialized = false;
            // if (initialized)
            //     return;
            // initialized = true;
            // core().initialize();
            // const auto models = object->findChildren<FolderItemModel*>();
            // for (FolderItemModel* model : models)
            //     model->reload();
        },
        Qt::QueuedConnection);
    engine.loadFromModule("Cloud", "Main");

    const int code = QGuiApplication::exec();
    // shutdown_core();
    return code;
}
