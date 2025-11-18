import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6

Page {
    id: soundEffectPage
    objectName: "mainPage"
    allowedOrientations: Orientation.All

    SoundEffect {
        id: soundEffect
        source: "file:///opt/app/ru.template.Multimedia/current/data/soundeffects/gun.wav"
        volume: volumeSlider.value
        loops: SoundEffect.Infinite

        onStatusChanged: {
            console.log("Sound status:", status)
            if (status === SoundEffect.Error) {
                console.log("Error: Cannot load sound file")
            } else if (status === SoundEffect.Ready) {
                console.log("Sound loaded successfully")
            }
        }

        onPlayingChanged: {
            if (playing) {
                playTimer.start()
            } else {
                playTimer.stop()
                isPlayed = false
                currentLoop = 0
                repeatShowSlider.value = 0
            }
        }
    }

    property bool isPlayed: false
    property int currentLoop: 0
    property int soundDuration: 1000

    Timer {
        id: playTimer
        interval: soundDuration
        repeat: true
        onTriggered: {
            currentLoop++
            repeatShowSlider.value = currentLoop

            if (currentLoop >= repeatSlider.value) {
                soundEffect.stop()
                playTimer.stop()
            }
        }
    }

    PageHeader {
        title: qsTr("Sound Effect")
    }

    MouseArea {
        id: touchHandler
        anchors.fill: parent
        onClicked: {
            if (isPlayed) {
                soundEffect.stop()
                isPlayed = false
                currentLoop = 0
                repeatShowSlider.value = 0
                playTimer.stop()
            } else {
                currentLoop = 0
                repeatShowSlider.value = 0
                soundEffect.play()
                isPlayed = true
            }
        }
    }

    Column {
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }
        spacing: Theme.paddingLarge

        Slider {
            id: volumeSlider
            label: qsTr("Volume")
            value: 0.5
            valueText: value.toFixed(1)
            minimumValue: 0
            maximumValue: 1
            stepSize: 0.1
            width: parent.width - Theme.paddingLarge * 2
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Slider {
            id: repeatSlider
            label: "Repeats"
            value: 1
            valueText: value
            minimumValue: 1
            maximumValue: 10
            stepSize: 1
            width: parent.width - Theme.paddingLarge * 2
            anchors.horizontalCenter: parent.horizontalCenter

            onValueChanged: {
                repeatShowSlider.maximumValue = value
            }
        }

        Slider {
            id: repeatShowSlider
            label: "Repeats passed"
            value: 0
            valueText: value
            minimumValue: 0
            maximumValue: repeatSlider.value
            width: parent.width - Theme.paddingLarge * 2
            anchors.horizontalCenter: parent.horizontalCenter
            enabled: false
        }
    }

    Component.onCompleted: {
        repeatShowSlider.maximumValue = repeatSlider.value
    }
}
