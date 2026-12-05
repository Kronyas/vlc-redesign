/*****************************************************************************
 * Copyright (C) 2026 VLC authors and VideoLAN
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * ( at your option ) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston MA 02110-1301, USA.
 *****************************************************************************/
import QtQuick

// Still picture inside the player. Not a second application.
Item {
    id: root

    property url source
    property string title: ""

    signal stepRequested(int delta)

    property real zoom: 1.0

    function resetView() {
        zoom = 1.0
        flick.contentX = 0
        flick.contentY = 0
    }

    onSourceChanged: resetView()

    readonly property real fit: {
        if (!picture.implicitWidth || !picture.implicitHeight || width <= 0 || height <= 0)
            return 1
        return Math.min(width / picture.implicitWidth, height / picture.implicitHeight)
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: Math.max(width, picture.paintedWidth)
        contentHeight: Math.max(height, picture.paintedHeight)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Image {
            id: picture
            source: root.source
            asynchronous: true
            cache: false
            fillMode: Image.PreserveAspectFit
            width: implicitWidth * root.fit * root.zoom
            height: implicitHeight * root.fit * root.zoom
            x: Math.max(0, (flick.width - width) / 2)
            y: Math.max(0, (flick.height - height) / 2)
            smooth: true
        }
    }

    WheelHandler {
        onWheel: (event) => {
            const next = root.zoom * (event.angleDelta.y > 0 ? 1.1 : 1 / 1.1)
            root.zoom = Math.max(0.1, Math.min(16, next))
            event.accepted = true
        }
    }

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 12
        color: "#f2f2f2"
        text: (root.title ? root.title + "   " : "")
              + (picture.status === Image.Ready
                 ? picture.implicitWidth + "×" + picture.implicitHeight
                 : "")
    }

    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Right) {
            root.stepRequested(1)
            event.accepted = true
        } else if (event.key === Qt.Key_Left) {
            root.stepRequested(-1)
            event.accepted = true
        } else if (event.key === Qt.Key_0) {
            root.resetView()
            event.accepted = true
        }
    }
}
