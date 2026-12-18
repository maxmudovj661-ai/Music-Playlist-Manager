
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>

#include "RsaController.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // C++ boshqaruv obyektini yaratamiz
    RsaController controller;

    // QML interfeysiga rsa nomi bilan uzatamiz
    engine.rootContext()->setContextProperty(
        "rsa", &controller
    );

    engine.loadFromModule("RSASecurity", "Main");

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "Failed to load QML interface!";
        return -1;
    }

    return app.exec();
}
