import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: mainPage
    allowedOrientations: Orientation.All

    PageHeader {
        title: "Multimedia App"
    }

    Column {
        anchors.centerIn: parent
        spacing: Theme.paddingLarge
        width: parent.width - 2 * Theme.horizontalPageMargin

        Button {
            text: "Sound Effects"
            width: parent.width
            onClicked: pageStack.push(Qt.resolvedUrl("SoundEffectPage.qml"))
        }

        Button {
            text: "Video Player"
            width: parent.width
            onClicked: pageStack.push(Qt.resolvedUrl("VideoPlayerPage.qml"))
        }

        Button {
            text: "Audio Playlist"
            width: parent.width
            onClicked: pageStack.push(Qt.resolvedUrl("PlaylistPage.qml"))
        }

        Button {
            text: "Dictaphone"
            width: parent.width
            onClicked: pageStack.push(Qt.resolvedUrl("DictaphonePage.qml"))
        }
    }
}
