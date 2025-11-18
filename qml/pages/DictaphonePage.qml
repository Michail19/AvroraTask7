import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Multimedia 1.0

Page {
    allowedOrientations: Orientation.All

    property string filePath: ""
    property int recordDuration: 0
    property int playPosition: 0

    AudioRecorder {
        id: audioRecorder
        audioInput: "default"

        onStateChanged: {
            console.log("Recorder state changed:", state)
            if (state === AudioRecorder.StoppedState && filePath !== "") {
                console.log("Recording stopped, reloading player with:", filePath)
                audioPlayer.source = ""
                audioPlayer.source = "file://" + filePath
            }
        }

        onDurationChanged: {
            recordDuration = duration / 1000
        }

        onError: {
            console.log("Recorder error:", error, errorString)
        }
    }

    Audio {
        id: audioPlayer
        onPositionChanged: {
            playPosition = position / 1000
        }
        onStatusChanged: {
            console.log("Player status:", status)
            if (status === MediaPlayer.Loading) {
                console.log("Loading audio file")
            } else if (status === MediaPlayer.Loaded) {
                console.log("Audio file loaded")
            } else if (status === MediaPlayer.InvalidMedia) {
                console.log("Invalid media")
            }
        }
        onError: {
            console.log("Player error:", error, errorString)
        }
    }

    function getRecordingPath() {
        var musicPath = StandardPaths.music
        var timestamp = new Date().toISOString().replace(/[:.]/g, "-")
        return musicPath + "/record_" + timestamp + ".wav"
    }

    function startRecording() {
        filePath = getRecordingPath()
        console.log("Starting recording to:", filePath)
        audioRecorder.outputLocation = "file://" + filePath
        audioRecorder.record()
    }

    function stopRecording() {
        console.log("Stopping recording")
        audioRecorder.stop()
    }

    function pauseRecording() {
        if (audioRecorder.state === AudioRecorder.RecordingState) {
            audioRecorder.pause()
        } else if (audioRecorder.state === AudioRecorder.PausedState) {
            audioRecorder.record()
        }
    }

    function startPlayback() {
        if (filePath !== "") {
            console.log("Starting playback of:", filePath)
            audioPlayer.source = "file://" + filePath
            audioPlayer.play()
        }
    }

    function pausePlayback() {
        if (audioPlayer.playbackState === MediaPlayer.PlayingState) {
            audioPlayer.pause()
        } else if (audioPlayer.playbackState === MediaPlayer.PausedState) {
            audioPlayer.play()
        }
    }

    function stopPlayback() {
        audioPlayer.stop()
        playPosition = 0
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: contentColumn.height

        Column {
            id: contentColumn
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Dictaphone")
            }

            SectionHeader {
                text: qsTr("Recording Info")
            }

            Label {
                id: recordInfo
                anchors {
                    left: parent.left
                    right: parent.right
                    margins: Theme.horizontalPageMargin
                }
                text: qsTr("Recorded time: %1 seconds").arg(
                    audioRecorder.state !== AudioRecorder.StoppedState ?
                    recordDuration :
                    (audioPlayer.duration > 0 ? Math.floor(audioPlayer.duration / 1000) : 0)
                )
                color: Theme.highlightColor
                font.pixelSize: Theme.fontSizeMedium
            }

            SectionHeader {
                text: qsTr("Playback Info")
            }

            Label {
                id: playInfo
                anchors {
                    left: parent.left
                    right: parent.right
                    margins: Theme.horizontalPageMargin
                }
                text: qsTr("Current position: %1 seconds").arg(playPosition)
                color: Theme.highlightColor
                font.pixelSize: Theme.fontSizeMedium
            }

            Label {
                anchors {
                    left: parent.left
                    right: parent.right
                    margins: Theme.horizontalPageMargin
                }
                text: {
                    if (audioRecorder.state === AudioRecorder.RecordingState)
                        return qsTr("Status: Recording...")
                    else if (audioRecorder.state === AudioRecorder.PausedState)
                        return qsTr("Status: Recording Paused")
                    else if (audioPlayer.playbackState === MediaPlayer.PlayingState)
                        return qsTr("Status: Playing")
                    else if (audioPlayer.playbackState === MediaPlayer.PausedState)
                        return qsTr("Status: Playback Paused")
                    else
                        return qsTr("Status: Ready")
                }
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall
            }

            SectionHeader {
                text: qsTr("Controls")
            }

            Row {
                id: buttonsRow
                width: parent.width
                height: Theme.itemSizeLarge
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.paddingLarge

                IconButton {
                    id: startRecordButton
                    icon.source: "image://theme/icon-m-call-recording-on"
                    onClicked: startRecording()
                    visible: audioRecorder.state === AudioRecorder.StoppedState &&
                            audioPlayer.playbackState !== MediaPlayer.PlayingState &&
                            audioPlayer.playbackState !== MediaPlayer.PausedState
                }

                IconButton {
                    id: pauseRecordButton
                    icon.source: audioRecorder.state === AudioRecorder.PausedState ?
                                "image://theme/icon-m-play" : "image://theme/icon-m-pause"
                    onClicked: pauseRecording()
                    visible: audioRecorder.state === AudioRecorder.RecordingState ||
                            audioRecorder.state === AudioRecorder.PausedState
                }

                IconButton {
                    id: stopRecordButton
                    icon.source: "image://theme/icon-m-call-recording-off"
                    onClicked: stopRecording()
                    visible: audioRecorder.state === AudioRecorder.RecordingState ||
                            audioRecorder.state === AudioRecorder.PausedState
                }

                IconButton {
                    id: startPlayButton
                    icon.source: "image://theme/icon-m-play"
                    onClicked: startPlayback()
                    visible: audioPlayer.playbackState === MediaPlayer.StoppedState &&
                            audioRecorder.state === AudioRecorder.StoppedState
                    enabled: filePath !== ""
                }

                IconButton {
                    id: pausePlayButton
                    icon.source: audioPlayer.playbackState === MediaPlayer.PausedState ?
                                "image://theme/icon-m-play" : "image://theme/icon-m-pause"
                    onClicked: pausePlayback()
                    visible: audioPlayer.playbackState === MediaPlayer.PlayingState ||
                            audioPlayer.playbackState === MediaPlayer.PausedState
                }

                IconButton {
                    id: stopPlayButton
                    icon.source: "image://theme/icon-m-clear"
                    onClicked: stopPlayback()
                    visible: audioPlayer.playbackState === MediaPlayer.PlayingState ||
                            audioPlayer.playbackState === MediaPlayer.PausedState
                }
            }

            Label {
                anchors {
                    left: parent.left
                    right: parent.right
                    margins: Theme.horizontalPageMargin
                }
                text: filePath !== "" ? qsTr("File: %1").arg(filePath.split('/').pop()) : qsTr("No file recorded")
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeTiny
                truncationMode: TruncationMode.Fade
                visible: filePath !== ""
            }

            Slider {
                id: progressSlider
                width: parent.width
                minimumValue: 0
                maximumValue: audioPlayer.duration > 0 ? audioPlayer.duration : 1
                value: audioPlayer.position
                enabled: audioPlayer.seekable && audioPlayer.playbackState !== MediaPlayer.StoppedState

                onReleased: {
                    audioPlayer.seek(value)
                }

                visible: filePath !== "" && audioPlayer.duration > 0
            }
        }
    }

    Component.onCompleted: {
        console.log("Dictaphone page loaded")
    }

    onStatusChanged: {
        if (status === PageStatus.Deactivating) {
            console.log("Page deactivating, stopping media")
            if (audioRecorder.state !== AudioRecorder.StoppedState) {
                audioRecorder.stop()
            }
            if (audioPlayer.playbackState !== MediaPlayer.StoppedState) {
                audioPlayer.stop()
            }
        }
    }
}
