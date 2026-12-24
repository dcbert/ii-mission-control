import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.ii.bar
import qs.services

/** System gauges on the left of the workspaces. Higher tiers mean wider screens. */
MouseArea {
    id: root

    property int tier: 0

    implicitWidth: row.implicitWidth + 8
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    acceptedButtons: Qt.NoButton

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: root.tier === 0 ? 6 : 14

        TelemetryGauge {
            label: "CPU"
            value: ResourceUsage.cpuUsage
            detail: Telemetry.hasTemperature ? `${Math.round(Telemetry.temperature)} °C` : "LOAD"
            detailTemplate: "000 °C"
            showDetail: root.tier > 0
            warning: value * 100 >= Config.options.bar.resources.cpuWarningThreshold
        }
        TelemetryGauge {
            visible: root.tier >= 2 && Telemetry.hasGpu
            label: "GPU"
            value: Telemetry.gpuUsage
            detail: `${Math.round(Telemetry.gpuTemperature)} °C`
            detailTemplate: "000 °C"
        }
        TelemetryGauge {
            visible: root.tier >= 2 && Telemetry.hasGpu
            label: "VRAM"
            value: Telemetry.gpuMemoryUsed / Telemetry.gpuMemoryTotal
            detail: `${(Telemetry.gpuMemoryUsed / 1024).toFixed(1)} GB`
            warning: value >= 0.95
        }
        TelemetryGauge {
            label: "MEM"
            value: ResourceUsage.memoryUsedPercentage
            detail: `${(ResourceUsage.memoryUsed / 1048576).toFixed(1)} GB`
            showDetail: root.tier > 0
            warning: value * 100 >= Config.options.bar.resources.memoryWarningThreshold
        }
        DiskGauge {
            visible: root.tier === 1
            disk: Telemetry.rootDisk
            label: "DISK"
        }
        TelemetryGauge {
            visible: root.tier === 0
            label: "NET"
            value: Telemetry.rateLevel(Telemetry.totalRate)
            reading: Telemetry.rateValue(Telemetry.totalRate)
            showDetail: false
        }
    }

    ResourcesPopup {
        hoverTarget: root
    }
}
