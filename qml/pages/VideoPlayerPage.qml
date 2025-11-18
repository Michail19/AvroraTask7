import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6

Page {
    allowedOrientations: Orientation.All

    onStatusChanged: {
        if (status !== PageStatus.Active && player.playbackState === MediaPlayer.PlayingState) {
            player.pause()
        }
    }

    SilicaFlickable {
        anchors.fill: parent

        Video {
            id: player
            width: parent.width
            height: parent.height - progressSlider.height
            autoPlay: true

            onPositionChanged: {
                progressSlider.value = position
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (player.playbackState === MediaPlayer.PlayingState) {
                        player.pause()
                    } else {
                        player.play()
                    }
                }
            }
        }

        PullDownMenu {
            id: videoSelectMenu
            quickSelect: true

            MenuItem {
                text: qsTr("Select video")
                onClicked: {
                    var dialog = pageStack.push("Sailfish.Pickers.FilePickerPage", {
                        nameFilters: ["*.mp4", "*.avi", "*.mkv", "*.mov", "*.wmv"],
                        title: qsTr("Select video file")
                    })
                    dialog.accepted.connect(function() {
                        if (dialog.selectedContent) {
                            player.source = dialog.selectedContent
                            if (player.playbackState === MediaPlayer.StoppedState) {
                                player.play()
                            }
                        }
                    })
                }
            }

            onClicked: {
                if (player.playbackState === MediaPlayer.PlayingState) {
                    player.pause()
                } else if (player.playbackState === MediaPlayer.PausedState) {
                    player.play()
                }
            }
        }
    }

    Slider {
        id: progressSlider
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        minimumValue: 0
        maximumValue: player.duration
        value: player.position
        enabled: player.seekable

        onReleased: {
            player.seek(value)
        }
    }
}
