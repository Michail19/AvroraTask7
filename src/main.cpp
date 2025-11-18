#include <auroraapp.h>
#include <QtQuick>
#include <QtMultimedia>
#include "audiorecorder.h"

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> application(Aurora::Application::application(argc, argv));
    application->setOrganizationName(QStringLiteral("ru.template"));
    application->setApplicationName(QStringLiteral("Multimedia"));

    qmlRegisterType<QMediaPlayer>("Multimedia", 1, 0, "MediaPlayer");
    qmlRegisterType<QAudioRecorder>("Multimedia", 1, 0, "AudioRecorder");
    qmlRegisterType<QCamera>("Multimedia", 1, 0, "Camera");
    qmlRegisterType<QMediaPlaylist>("Multimedia", 1, 0, "MediaPlaylist");

    qmlRegisterType<AudioRecorder>("Multimedia", 1, 0, "AudioRecorder");

    QScopedPointer<QQuickView> view(Aurora::Application::createView());
    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/Multimedia.qml")));
    view->show();

    return application->exec();
}
