import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6

Page {
    id: videoPlayerPage
    allowedOrientations: Orientation.All

    property string videoSource: ""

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
            height: parent.height - controlsColumn.height
            autoPlay: true
            source: videoPlayerPage.videoSource

            onPositionChanged: {
                progressSlider.value = position
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    togglePlayPause()
                }
            }
        }

        PullDownMenu {
            id: videoSelectMenu
            quickSelect: true

            MenuItem {
                text: qsTr("Выбрать видео")

                onClicked: {
                    // Функция для обработки выбора файла
                    function handleFileSelection() {
                        var dialog = pageStack.currentPage
                        if (dialog && dialog.selectedContentChanged) {
                            dialog.selectedContentChanged.connect(function() {
                                if (dialog.selectedContent) {
                                    videoPlayerPage.videoSource = dialog.selectedContent
                                    player.play()
                                    // Отключаем отслеживание после успеха
                                    pageStack.currentPageChanged.disconnect(handleFileSelection)
                                }
                            })
                        }
                    }

                    pageStack.push("Sailfish.Pickers.FilePickerPage", {
                        nameFilters: [ "*.mp4", "*.avi", "*.mkv", "*.mov", "*.wmv" ],
                        title: qsTr("Выберите видеофайл")
                    })

                    // Подключаемся к изменению текущей страницы
                    pageStack.currentPageChanged.connect(handleFileSelection)
                }
            }

            onClicked: {
                togglePlayPause()
            }
        }
    }

    Column {
        id: controlsColumn
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }

        Slider {
            id: progressSlider
            width: parent.width
            minimumValue: 0
            maximumValue: player.duration > 0 ? player.duration : 1
            value: player.position
            enabled: player.seekable

            onReleased: {
                player.seek(value)
            }
        }

        Button {
            id: rewindButton
            width: parent.width
            height: Theme.itemSizeLarge
            text: "Перемотать в начало"

            onClicked: {
                player.seek(0)
            }
        }

        Button {
            id: playPauseButton
            width: parent.width
            height: Theme.itemSizeLarge
            text: player.playbackState === MediaPlayer.PlayingState ?
                  "Пауза" : "Воспроизведение"

            onClicked: {
                togglePlayPause()
            }
        }
    }

    function togglePlayPause() {
        if (player.playbackState === MediaPlayer.PlayingState) {
            player.pause()
        } else {
            player.play()
        }
    }
}
