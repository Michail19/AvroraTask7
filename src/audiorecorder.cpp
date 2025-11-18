#include "audiorecorder.h"
#include <QStandardPaths>
#include <QDir>

AudioRecorder::AudioRecorder(QObject *parent)
    : QAudioRecorder(parent)
{
    QAudioEncoderSettings audioSettings;
    audioSettings.setCodec("audio/PCM");
    audioSettings.setQuality(QMultimedia::HighQuality);
    this->setAudioSettings(audioSettings);
    this->setContainerFormat("wav");
}
