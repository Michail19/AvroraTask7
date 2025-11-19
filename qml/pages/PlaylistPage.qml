import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Pickers 1.0

Page {
    allowedOrientations: Orientation.All

    property var metaBySource: ({})
    property string currentSource: ""

    onStatusChanged: {
        if (status !== PageStatus.Active && player.playbackState === MediaPlayer.PlayingState) {
            player.pause()
        }
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: contentColumn.height

        PullDownMenu {
            MenuItem {
                text: qsTr("Add music")
                onClicked: {
                    var dialog = pageStack.push("Sailfish.Pickers.FilePickerPage", {
                        nameFilters: ["*.mp3", "*.wav", "*.ogg", "*.flac", "*.m4a", "*.aac"],
                        title: qsTr("Select audio files")
                    })

                    console.log("Dialog returned:", dialog)
                    console.log("Type:", dialog ? dialog.toString() : "undefined")

                    dialog.onStatusChanged = function() {
                        if (dialog.status === PageStatus.Inactive && dialog.selectedContent) {

                            console.log("Picked:", dialog.selectedContent)

                            for (var i = 0; i < dialog.selectedContent.length; i++) {
                                var fileUrl = dialog.selectedContent[i]
                                playlist.addItem(fileUrl)

                                var fileName = fileUrl.toString().split('/').pop()
                                var title = fileName.replace(/\.[^/.]+$/, "")

                                metaBySource[fileUrl] = {
                                    title: title,
                                    fileName: fileName,
                                    filePath: fileUrl,
                                    mimeType: "audio/mpeg"
                                }
                            }

                            if (playlist.itemCount > 0 && player.playbackState !== MediaPlayer.PlayingState) {
                                playlist.currentIndex = 0
                                player.play()
                            }
                        }
                    }
                }
            }
        }

        Column {
            id: contentColumn
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Playlist")
            }

            Item {
                width: parent.width
                height: Theme.itemSizeMedium

                Label {
                    anchors {
                        left: parent.left
                        right: parent.right
                        margins: Theme.horizontalPageMargin
                        verticalCenter: parent.verticalCenter
                    }
                    text: currentSource && metaBySource[currentSource] ?
                          qsTr("Now playing: ") + metaBySource[currentSource].title :
                          qsTr("No track playing")
                    color: Theme.highlightColor
                    font.pixelSize: Theme.fontSizeSmall
                    truncationMode: TruncationMode.Fade
                }
            }

            Row {
                id: buttonsRow
                width: parent.width
                height: Theme.itemSizeMedium
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.paddingLarge

                IconButton {
                    icon.source: "image://theme/icon-m-shuffle"
                    onClicked: {
                        if (playlist.itemCount > 0) {
                            playlist.shuffle()
                        }
                    }
                    enabled: playlist.itemCount > 0
                }

                IconButton {
                    icon.source: "image://theme/icon-m-previous"
                    onClicked: {
                        if (playlist.itemCount > 0) {
                            if (playlist.currentIndex > 0) {
                                playlist.previous()
                            } else {
                                playlist.currentIndex = playlist.itemCount - 1
                            }
                        }
                    }
                    enabled: playlist.itemCount > 0
                }

                IconButton {
                    icon.source: "image://theme/icon-m-next"
                    onClicked: {
                        if (playlist.itemCount > 0) {
                            if (playlist.currentIndex < playlist.itemCount - 1) {
                                playlist.next()
                            } else {
                                playlist.currentIndex = 0
                            }
                        }
                    }
                    enabled: playlist.itemCount > 0
                }
            }

            SectionHeader {
                text: qsTr("Playlist") + " (" + playlist.itemCount + ")"
            }

            SilicaListView {
                id: playlistView
                width: parent.width
                height: Math.min(implicitHeight, Screen.height - buttonsRow.height - 200)
                model: playlist

                delegate: ListItem {
                    id: playlistItem
                    width: parent.width
                    contentHeight: Theme.itemSizeMedium

                    Label {
                        id: titleLabel
                        anchors {
                            left: parent.left
                            right: parent.right
                            margins: Theme.horizontalPageMargin
                            verticalCenter: parent.verticalCenter
                        }
                        text: metaBySource[model.source] ? metaBySource[model.source].title :
                              (metaBySource[modelData] ? metaBySource[modelData].title :
                              (typeof modelData === 'string' ? modelData.split('/').pop().replace(/\.[^/.]+$/, "") : ""))
                        color: playlistItem.highlighted ? Theme.highlightColor : Theme.primaryColor
                        font.weight: currentSource === model.source || currentSource === modelData ? Font.Bold : Font.Normal
                        truncationMode: TruncationMode.Fade
                    }

                    onClicked: {
                        playlist.currentIndex = index
                        player.play()
                    }

                    menu: ContextMenu {
                        MenuItem {
                            text: qsTr("Remove from playlist")
                            onClicked: {
                                var sourceToRemove = model.source || modelData
                                var wasCurrent = currentSource === sourceToRemove

                                if (wasCurrent) {
                                    player.stop()
                                    currentSource = ""
                                }

                                playlist.removeItem(index)
                                delete metaBySource[sourceToRemove]

                                if (wasCurrent && playlist.itemCount > 0) {
                                    var newIndex = Math.min(index, playlist.itemCount - 1)
                                    playlist.currentIndex = newIndex
                                    player.play()
                                }
                            }
                        }
                    }
                }

                VerticalScrollDecorator {}

                Label {
                    anchors.centerIn: parent
                    text: qsTr("No tracks in playlist")
                    color: Theme.secondaryColor
                    visible: playlist.itemCount === 0
                }
            }
        }
    }

    Playlist {
        id: playlist
        onCurrentIndexChanged: {
            if (currentIndex >= 0 && currentItem) {
                currentSource = currentItem.source
            }
        }
    }

    Audio {
        id: player
        playlist: playlist
        autoPlay: false
        onSourceChanged: {
            if (source) {
                currentSource = source
            }
        }
        onStatusChanged: {
            if (status === MediaPlayer.EndOfMedia && playlist.itemCount > 0) {
                if (playlist.currentIndex < playlist.itemCount - 1) {
                    playlist.next()
                } else {
                    playlist.currentIndex = 0
                }
            }
        }
    }
}
