import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.ii.bar
import qs.services

/** CPU, memory and network gauges. Replaces the stock Resources widget in the bar. */
MouseArea {
    id: root

    property bool compact: false

    implicitWidth: row.implicitWidth + 8
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.NoButton

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: root.compact ? 6 : 14

        TelemetryGauge {
            label: "CPU"
            value: ResourceUsage.cpuUsage
            detail: Telemetry.hasTemperature ? `${Math.round(Telemetry.temperature)} °C` : "LOAD"
            detailTemplate: "000 °C"
            showDetail: !root.compact
            warning: value * 100 >= Config.options.bar.resources.cpuWarningThreshold
        }
        TelemetryGauge {
            label: "MEM"
            value: ResourceUsage.memoryUsedPercentage
            detail: `${(ResourceUsage.memoryUsed / 1048576).toFixed(1)} GB`
            showDetail: !root.compact
            warning: value * 100 >= Config.options.bar.resources.memoryWarningThreshold
        }
        TelemetryGauge {
            label: "NET"
            value: Telemetry.netLevel
            reading: Telemetry.rateValue(Telemetry.totalRate)
            detail: Telemetry.rateUnit(Telemetry.totalRate)
            detailTemplate: "MB/S"
            showDetail: !root.compact
        }
    }

    ResourcesPopup {
        hoverTarget: root
    }
}
