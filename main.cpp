#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "networkmanager.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;

    NetworkManager netManager;
    engine.rootContext()->setContextProperty("api", &netManager);

    const QUrl url(QStringLiteral("qrc:/qt/qml/FacebookAI/Main.qml"));
    engine.load(url);

    return app.exec();
}
