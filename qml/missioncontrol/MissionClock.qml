import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.bar
import qs.services

/**
 * Local time and date, plus a mission counter: T- while a Pomodoro runs,
 * T+ while the stopwatch runs, and time since boot otherwise.
 */
Item {
    id: root

    property bool showDate: true
    property bool showMissionTime: true

    // Without room for both, a running timer takes the clock's place and the time moves to its caption
    readonly property bool compact: counting && !showMissionTime
    readonly property bool counting: TimerService.pomodoroRunning || TimerService.stopwatchRunning
    readonly property string counterLabel: TimerService.pomodoroRunning ? (TimerService.pomodoroBreak ? "Break" : "Focus")
        : TimerService.stopwatchRunning ? "Stopwatch" : "Uptime"
    readonly property string counter: TimerService.pomodoroRunning ? `T-${Telemetry.missionTime(TimerService.pomodoroSecondsLeft)}`
        : TimerService.stopwatchRunning ? `T+${Telemetry.missionTime(TimerService.stopwatchTime / 100)}`
        : `T+${Telemetry.missionTime(Telemetry.uptimeSeconds)}`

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
            visible: !root.compact
            Layout.alignment: Qt.AlignVCenter
            Caption {
                visible: root.showDate
                text: DateTime.longDate
            }
            FixedText {
                text: DateTime.time
                pixelSize: root.showDate ? 16 : 18
            }
        }

        Rectangle {
            visible: root.showMissionTime
            implicitWidth: 1
            implicitHeight: 22
            color: Appearance.colors.colOutlineVariant
        }

        Column {
            id: counterColumn
            visible: root.showMissionTime || root.counting
            Layout.alignment: Qt.AlignVCenter
            Caption {
                text: root.compact ? `${DateTime.time}  ${root.counterLabel}` : root.counterLabel
            }
            FixedText {
                text: root.counter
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
