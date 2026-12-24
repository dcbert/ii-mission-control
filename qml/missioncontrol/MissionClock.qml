import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar
import qs.services

/** Local time and date, plus a T+ counter that runs from boot. */
Item {
    id: root

    property bool showDate: true
    property bool showMissionTime: true

    implicitWidth: row.implicitWidth
    implicitHeight: Appearance.sizes.barHeight

    component Caption: StyledText {
        color: Appearance.colors.colSubtext
        font.pixelSize: 10
        font.letterSpacing: 1
        font.weight: Font.Bold
        font.capitalization: Font.AllUppercase
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 14

        Column {
            Layout.alignment: Qt.AlignVCenter
            Caption {
                visible: root.showDate
                text: DateTime.longDate
            }
            StyledText {
                text: DateTime.time
                color: Appearance.m3colors.m3onBackground
                font.pixelSize: root.showDate ? 16 : 18
                font.weight: Font.Bold
            }
        }

        Rectangle {
            visible: root.showMissionTime
            implicitWidth: 1
            implicitHeight: 22
            color: Appearance.colors.colOutlineVariant
        }

        Column {
            visible: root.showMissionTime
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Math.ceil(missionMetrics.advanceWidth)
            Caption {
                text: "Uptime"
            }
            StyledText {
                text: `T+${Telemetry.missionTime(Telemetry.uptimeSeconds)}`
                color: Appearance.m3colors.m3onBackground
                font.pixelSize: 16
                font.weight: Font.Bold
            }
            TextMetrics {
                id: missionMetrics
                text: Telemetry.uptimeSeconds >= 86400 ? "T+00D 00:00:00" : "T+00:00:00"
                font.family: Appearance.font.family.main
                font.pixelSize: 16
                font.weight: Font.Bold
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: !Config.options.bar.tooltips.clickToShow
        acceptedButtons: Qt.NoButton

        ClockWidgetPopup {
            hoverTarget: mouseArea
        }
    }
}
