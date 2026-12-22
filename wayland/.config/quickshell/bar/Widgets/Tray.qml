import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.Commons

Row {
  id: root

  spacing: 8
  anchors.verticalCenter: parent ? parent.verticalCenter : undefined

  Repeater {
    model: SystemTray.items

    delegate: Item {
      id: entry
      required property var modelData
      readonly property int sz: 20
      implicitWidth: sz
      implicitHeight: sz
      anchors.verticalCenter: parent.verticalCenter

      Image {
        anchors.centerIn: parent
        // puts the icon on whole pixels at scale 1.25, otherwise it's blurred
        anchors.verticalCenterOffset: -1
        width: entry.sz
        height: entry.sz
        source: entry.modelData.icon
        // picks the biggest tray pixmap; the small one gets upscaled and blurry
        sourceSize.width: 64
        sourceSize.height: 64
        fillMode: Image.PreserveAspectFit
        smooth: true
      }

      QsMenuAnchor {
        id: trayMenu
        menu: entry.modelData.menu
        anchor.item: entry
        anchor.rect.x: entry.width / 2
        anchor.rect.y: entry.height + 4
      }

      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
          if (mouse.button === Qt.LeftButton) {
            if (entry.modelData.onlyMenu && entry.modelData.hasMenu)
              trayMenu.open()
            else
              entry.modelData.activate()
          } else if (mouse.button === Qt.MiddleButton) {
            entry.modelData.secondaryActivate()
          } else if (mouse.button === Qt.RightButton && entry.modelData.hasMenu) {
            trayMenu.open()
          }
        }
        onWheel: wheel => entry.modelData.scroll(wheel.angleDelta.y, false)
      }
    }
  }
}
