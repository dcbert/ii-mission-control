"""Edits to stock illogical-impulse files: {relative path: [(old, new), ...]}.

Every `old` must occur in the file, and every `new` must be unique enough to be
reversed. If any edit in a file does not match, the whole file is left alone.
"""

DIALOG_BLEED = [("-Appearance.rounding.large", "-23 /* dialog padding */")]
SQUARE_BUTTON = [("buttonRadius: height / 2", "buttonRadius: 0 // square")]

EDITS = {
    "modules/common/Appearance.qml": [
        (
            """        property int unsharpenmore: 6
        property int verysmall: 8
        property int small: 12
        property int normal: 17
        property int large: 23
        property int verylarge: 30
        property int full: 9999
        property int screenRounding: large
        property int windowRounding: 18
""",
            """        property int unsharpenmore: 0
        property int verysmall: 0
        property int small: 0
        property int normal: 0
        property int large: 0
        property int verylarge: 0
        property int full: 0
        property int screenRounding: 4 // Also used as spacing; panels subtract 4 for their radius
        property int windowRounding: 0
""",
        ),
        ('iconMaterial: "Material Symbols Rounded"', 'iconMaterial: "Material Symbols Sharp"'),
        ("expressiveFastSpatial: [0.42, 1.67, 0.21, 0.90, 1, 1]", "expressiveFastSpatial: [0.2, 0, 0, 1.00, 1, 1]"),
        ("expressiveDefaultSpatial: [0.38, 1.21, 0.22, 1.00, 1, 1]", "expressiveDefaultSpatial: [0.2, 0, 0, 1.0, 1, 1]"),
        ("expressiveSlowSpatial: [0.39, 1.29, 0.35, 0.98, 1, 1]", "expressiveSlowSpatial: [0.2, 0, 0, 1, 1, 1]"),
    ],
    "services/MaterialThemeLoader.qml": [
        (
            """        Appearance.m3colors.darkmode = (Appearance.m3colors.m3background.hslLightness < 0.5)
""",
            """        if (Appearance.m3colors.m3background.hslLightness < 0.5) {
            const missionControl = {
                background: "#000000", onBackground: "#ffffff",
                surface: "#000000", surfaceDim: "#000000", surfaceBright: "#2e2e2e",
                surfaceContainerLowest: "#000000", surfaceContainerLow: "#0a0a0a", surfaceContainer: "#121212",
                surfaceContainerHigh: "#1a1a1a", surfaceContainerHighest: "#262626",
                onSurface: "#ffffff", surfaceVariant: "#262626", onSurfaceVariant: "#d0d0d0",
                inverseSurface: "#ffffff", inverseOnSurface: "#000000",
                outline: "#8f8f8f", outlineVariant: "#3a3a3a", surfaceTint: "#ffffff",
                primary: "#ffffff", onPrimary: "#000000", primaryContainer: "#2e2e2e", onPrimaryContainer: "#ffffff",
                secondary: "#d0d0d0", onSecondary: "#000000", secondaryContainer: "#2e2e2e", onSecondaryContainer: "#ffffff",
                tertiary: "#b0b0b0", onTertiary: "#000000", tertiaryContainer: "#262626", onTertiaryContainer: "#ffffff",
                error: "#ff5449", onError: "#000000", errorContainer: "#4a0f0b", onErrorContainer: "#ffdad6"
            };
            for (const name in missionControl)
                Appearance.m3colors[`m3${name}`] = missionControl[name];
        }

        Appearance.m3colors.darkmode = (Appearance.m3colors.m3background.hslLightness < 0.5)
""",
        ),
    ],
    "modules/ii/bar/BarContent.qml": [
        (
            "import qs.modules.ii.bar.weather\n",
            "import qs.modules.ii.bar.weather\nimport qs.modules.ii.missioncontrol\n",
        ),
        (
            "Appearance.sizes.barCenterSideModuleWidthShortened : Appearance.sizes.barCenterSideModuleWidth\n",
            "Appearance.sizes.barCenterSideModuleWidthShortened : [Appearance.sizes.barCenterSideModuleWidth, 500, 740, 880][telemetryTier]\n"
            "    readonly property int telemetryTier: (!Config.options.bar.verbose || !(screen?.width >= 1800)) ? 0 : screen.width < 2500 ? 1 : screen.width < 3000 ? 2 : 3\n",
        ),
        (
            """            Resources {
                alwaysShowAllResources: root.useShortenedForm === 2
""",
            """            Item { // Keeps the readings next to the workspaces
                visible: root.useShortenedForm < 2
                Layout.fillWidth: true
            }

            TelemetryCluster {
                tier: root.telemetryTier
""",
        ),
        (
            """            Media {
                visible: root.useShortenedForm < 2
                Layout.fillWidth: true
""",
            """            LinkCluster {
                visible: root.useShortenedForm === 0
                tier: root.telemetryTier
                Layout.fillWidth: false
                Layout.leftMargin: root.telemetryTier > 1 ? 10 : 4
                Layout.rightMargin: root.telemetryTier > 1 ? 14 : 4
""",
        ),
        (
            """                ClockWidget {
                    showDate:""",
            """                MissionClock {
                    showMissionTime: root.telemetryTier > 0
                    Layout.maximumWidth: implicitWidth
                    Layout.minimumWidth: implicitWidth
                    Layout.leftMargin: root.telemetryTier > 1 ? 14 : 4
                    showDate:""",
        ),
        (
            "                UtilButtons {\n",
            """                NowPlaying {
                    visible: root.useShortenedForm < 2
                    Layout.fillWidth: true
                    Layout.minimumWidth: 32
                    Layout.leftMargin: root.telemetryTier > 1 ? 18 : 4
                }

                VolumeTank {
                    visible: root.telemetryTier > 1
                    Layout.rightMargin: 14
                }

                UtilButtons {
""",
        ),
        ("                BatteryIndicator {\n", "                PowerGauge {\n"),
        (
            "active: Config.options.bar.weather.enable\n",
            "active: Config.options.bar.weather.enable && root.telemetryTier > 0 // no room on small screens\n",
        ),
        (
            """                id: leftSidebarButton
""",
            """                id: leftSidebarButton
                visible: false // AI sidebar button
""",
        ),
    ],
    "modules/ii/bar/Workspaces.qml": [
        ("            blurEnabled: true\n", "            blurEnabled: false // dim only\n"),
        ("brightness: -0.1 * root.specialBlur", "brightness: -0.6 * root.specialBlur"),
        ("diameter: root.workspaceButtonWidth * 0.18", "diameter: 6 // even, like the track, so both share one centre"),
        ("radius: root.activeWorkspaceSize / 2", "radius: 0 // square hover"),
        ("radius: indicatorThickness / 2", "radius: 0 // square indicator"),
        (
            "        /////////////////// Occupied indicators ///////////////////\n",
            """        Rectangle { // Timeline track behind the workspace markers
            anchors.centerIn: parent
            width: root.vertical ? 2 : parent.width
            height: root.vertical ? parent.height : 2
            color: Appearance.colors.colOutlineVariant
        }

        /////////////////// Occupied indicators ///////////////////
""",
        ),
    ],
    "modules/common/widgets/Pill.qml": [("radius: Math.min(width, height) / 2", "radius: 0 // square")],
    "modules/common/widgets/Toolbar.qml": [("radius: height / 2", "radius: 0 // square")],
    "modules/common/widgets/ToolbarTabBar.qml": [("radius: height / 2", "radius: 0 // square")],
    "modules/common/widgets/StyledProgressBar.qml": [("radius: height / 2", "radius: 0 // square")],
    "modules/common/widgets/ToolbarTabButton.qml": SQUARE_BUTTON,
    "modules/common/widgets/ButtonGroup.qml": [
        (
            """topLeftRadius: rowLayout.children.length > 0 ? (rowLayout.children[0].radius + padding) : 
        Appearance?.rounding?.small
""",
            "topLeftRadius: 0 // square\n",
        ),
        (
            """topRightRadius: rowLayout.children.length > 0 ? (rowLayout.children[rowLayout.children.length - 1].radius + padding) : 
        Appearance?.rounding?.small
""",
            "topRightRadius: 0 // square\n",
        ),
    ],
    "modules/common/widgets/StyledComboBox.qml": SQUARE_BUTTON,
    "modules/common/widgets/ClippedProgressBar.qml": [("radius: 9999", "radius: 0 // square")],
    "modules/common/widgets/StyledScrollBar.qml": [("radius: width / 2", "radius: 0 // square")],
    "modules/common/widgets/KeyboardKey.qml": [("borderRadius: 5", "borderRadius: 0 // square")],
    "modules/common/widgets/MaterialTextArea.qml": [
        ("topLeftRadius: 4", "topLeftRadius: 0 // square"),
        ("topRightRadius: 4", "topRightRadius: 0 // square"),
    ],
    "modules/common/widgets/SelectionGroupButton.qml": [
        (
            "leftRadius: (toggled || leftmost) ? (height / 2) : Appearance.rounding.unsharpenmore",
            "leftRadius: 0 // square",
        ),
        (
            "rightRadius: (toggled || rightmost) ? (height / 2) : Appearance.rounding.unsharpenmore",
            "rightRadius: 0 // square",
        ),
    ],
    "modules/ii/lock/LockSurface.qml": [("radius: height / 2", "radius: 0 // square")],
    "modules/ii/overview/SearchWidget.qml": [
        ("radius: searchBar.height / 2 + searchBar.verticalPadding", "radius: 0 // square"),
    ],
    "modules/ii/sidebarRight/SidebarRightContent.qml": [("radius: height / 2", "radius: 0 // square")],
    "modules/ii/sidebarRight/notifications/NotificationStatusButton.qml": [
        ("buttonRadius: baseHeight / 2", "buttonRadius: 0 // square"),
    ],
    "modules/ii/sidebarRight/quickToggles/androidStyle/AndroidQuickToggleButton.qml": [
        ("buttonRadius: toggled ? Appearance.rounding.large : height / 2", "buttonRadius: 0 // square"),
    ],
    "modules/ii/sessionScreen/SessionActionButton.qml": [
        (
            "buttonRadius: (button.focus || button.down) ? size / 2 : Appearance.rounding.verylarge",
            "buttonRadius: 0 // square",
        ),
    ],
    "modules/ii/mediaControls/PlayerControl.qml": [
        ("root.player?.isPlaying ? Appearance?.rounding.normal : size / 2", "0 // square"),
        (
            """    property QtObject blendedColors: AdaptedMaterialScheme {
        color: artDominantColor
    }
""",
            """    property QtObject blendedColors: Appearance.colors
""",
        ),
        ("            id: blurredArt\n", "            id: blurredArt\n            visible: false // no tinted backdrop\n"),
        ("wavy: root.player?.isPlaying\n", "wavy: false\n"),
    ],
    "modules/ii/background/Background.qml": [
        ("import qs.modules.ii.background.widgets\n", "import qs.modules.ii.missioncontrol\nimport qs.modules.ii.background.widgets\n"),
        (
            "            WidgetCanvas {\n                id: widgetCanvas\n",
            """            BroadcastDesktop {
                anchors.fill: parent
                picture: wallpaper
                wallpaperPath: bgRoot.wallpaperPath
            }

            WidgetCanvas {
                id: widgetCanvas
""",
        ),
    ],
    "modules/ii/bar/NotificationUnreadCount.qml": [
        ("radius: Appearance.rounding.full", "radius: root.showUnreadCount ? 0 : 4 // small dot without a number"),
    ],
    "modules/ii/mediaControls/MediaControls.qml": [
        ("import qs.modules.common\n", "import qs.modules.common\nimport qs.modules.ii.missioncontrol\n"),
        (
            "Appearance.sizes.barHeight : ((panelWindow.screen.width / 2) - (osdWidth / 2) - widgetWidth)",
            "Appearance.sizes.barHeight : Telemetry.mediaX >= 0 ? Math.min(Telemetry.mediaX - Appearance.sizes.elevationMargin, panelWindow.screen.width - widgetWidth) : ((panelWindow.screen.width / 2) - (osdWidth / 2) - widgetWidth)",
        ),
    ],
    "modules/ii/overlay/StyledOverlayWidget.qml": SQUARE_BUTTON,
    "modules/ii/overlay/recorder/Recorder.qml": SQUARE_BUTTON,
    "modules/ii/overlay/notes/NotesContent.qml": SQUARE_BUTTON,
    "modules/ii/wallpaperSelector/WallpaperSelectorContent.qml": SQUARE_BUTTON,
    "modules/common/widgets/StyledRectangularShadow.qml": [
        ("blur: 0.9 * Appearance.sizes.elevationMargin", "blur: 0 // a hard 1px frame instead of a shadow"),
        ("offset: Qt.vector2d(0.0, 1.0)", "offset: Qt.vector2d(0, 0)"),
        ("color: Appearance.colors.colShadow", "color: Appearance.colors.colOutline"),
    ],
    "modules/common/widgets/shapes/ShapeCanvas.qml": [
        (
            """        ctx.clearRect(0, 0, width, height);
        if (!root.morph)
""",
            """        ctx.clearRect(0, 0, width, height);
        ctx.fillRect(0, 0, width, height); // every shape is a square
        if (true)
            return;
        if (!root.morph)
""",
        ),
    ],
    "modules/common/widgets/FloatingActionButton.qml": [("buttonRadius: baseSize / 14 * 4", "buttonRadius: 0 // square")],
    "modules/common/widgets/StyledSlider.qml": [
        (
            """trackRadius: trackWidth >= StyledSlider.Configuration.XL ? 21
        : trackWidth >= StyledSlider.Configuration.L ? 12
        : trackWidth >= StyledSlider.Configuration.M ? 9
        : trackWidth >= StyledSlider.Configuration.S ? 6
        : height / 2
""",
            "trackRadius: 0 // square\n",
        ),
        ("unsharpenRadius: Appearance.rounding.unsharpen", "unsharpenRadius: 0 // no rounding"),
        ("wavy: configuration === StyledSlider.Configuration.Wavy", "wavy: false"),
    ],
    "modules/common/widgets/NotificationAppIcon.qml": [
        ("color: isUrgent ? Appearance.colors.colPrimaryContainer", "color: isUrgent ? Appearance.colors.colError"),
        ("color: isUrgent ? Appearance.colors.colOnPrimaryContainer", "color: isUrgent ? Appearance.colors.colOnError"),
    ],
    "modules/common/widgets/NotificationGroup.qml": [
        (
            """        target: background
        visible: popup
""",
            """        target: background
        visible: popup
        color: root.notifications.some(n => n.urgency === NotificationUrgency.Critical.toString()) ? Appearance.colors.colError : Appearance.colors.colOutline
""",
        ),
    ],
    "scripts/colors/generate_colors_material.py": [
        (
            "boost_chroma_tone(hex_to_argb(material_colors['surfaceContainerLow']), 1.2, 0.95)\n",
            "boost_chroma_tone(hex_to_argb(material_colors['surfaceContainerLow']), 1.2, 0.95) if not darkmode else hex_to_argb('#000000')\n",
        ),
    ],
    "modules/common/widgets/WindowDialog.qml": [
        ("contentColumn.implicitHeight + dialogBackground.radius * 2", "contentColumn.implicitHeight + 23 * 2"),
        ("margins: dialogBackground.radius", "margins: 23 // dialog padding"),
    ],
    "modules/common/widgets/DialogListItem.qml": [
        ("horizontalPadding: Appearance.rounding.large", "horizontalPadding: 23 // dialog padding"),
    ],
    "modules/common/widgets/WindowDialogSeparator.qml": DIALOG_BLEED,
    "modules/ii/sidebarRight/bluetoothDevices/BluetoothDialog.qml": DIALOG_BLEED,
    "modules/ii/sidebarRight/wifiNetworks/WifiDialog.qml": DIALOG_BLEED,
    "modules/ii/sidebarRight/volumeMixer/VolumeDialogContent.qml": DIALOG_BLEED,
    "modules/ii/cheatsheet/CheatsheetKeybinds.qml": [
        ("anchors.margins: Appearance.rounding.small", "anchors.margins: 12 // content padding"),
    ],
}
