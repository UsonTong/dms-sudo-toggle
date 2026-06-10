import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import QtQuick.Layouts

PluginComponent {
    id: root

    readonly property string pluginIdValue: "dmsSudoToggle"
    readonly property string defaultOnCommand: "pkexec /usr/local/bin/sudo-on-polkit"
    readonly property string defaultOffCommand: "/usr/local/bin/sudo-off"
    readonly property string defaultStatusCommand: "sudo -n test -e /etc/sudoers.d/90-sudo-on-usontong && sudo -n grep -qxF '# Managed by sudo-on/sudo-off for usontong' /etc/sudoers.d/90-sudo-on-usontong"

    property bool isEnabled: false
    property bool isChecking: false
    property bool isBusy: false
    property bool expectedState: false
    property int fastChecksRemaining: 0

    property string label: pluginData.label || "sudo"
    property bool showLabel: pluginData.showLabel !== undefined ? pluginData.showLabel : true
    property string onCommand: pluginData.onCommand || root.defaultOnCommand
    property string offCommand: pluginData.offCommand || root.defaultOffCommand
    property string statusCommand: pluginData.statusCommand || root.defaultStatusCommand
    property int checkIntervalMs: pluginData.checkIntervalMs !== undefined ? parseInt(pluginData.checkIntervalMs) : 5000
    property bool showNotifications: pluginData.showNotifications !== undefined ? pluginData.showNotifications : false

    function _loadSettings() {
        if (typeof PluginService === "undefined" || !PluginService)
            return;

        root.label = PluginService.loadPluginData(root.pluginIdValue, "label", "sudo") || "sudo";
        root.showLabel = PluginService.loadPluginData(root.pluginIdValue, "showLabel", true);
        root.onCommand = PluginService.loadPluginData(root.pluginIdValue, "onCommand", root.defaultOnCommand) || root.defaultOnCommand;
        root.offCommand = PluginService.loadPluginData(root.pluginIdValue, "offCommand", root.defaultOffCommand) || root.defaultOffCommand;
        root.statusCommand = PluginService.loadPluginData(root.pluginIdValue, "statusCommand", root.defaultStatusCommand) || root.defaultStatusCommand;
        root.checkIntervalMs = parseInt(PluginService.loadPluginData(root.pluginIdValue, "checkIntervalMs", 5000)) || 5000;
        root.showNotifications = PluginService.loadPluginData(root.pluginIdValue, "showNotifications", false);
        statusTimer.interval = Math.max(1000, root.checkIntervalMs);
    }

    function _notifyInfo(title, message) {
        if (root.showNotifications && typeof ToastService !== "undefined")
            ToastService.showInfo(title, message);
    }

    function _notifyError(title, message) {
        if (root.showNotifications && typeof ToastService !== "undefined")
            ToastService.showError(title, message);
    }

    function _statusProbeCommand() {
        return "if " + root.statusCommand + "; then printf on; else printf off; fi";
    }

    function checkStatus() {
        if (root.isChecking || !root.statusCommand || root.statusCommand.trim() === "")
            return;

        root.isChecking = true;
        statusProcess.command = ["bash", "-lc", root._statusProbeCommand()];
        statusProcess.running = true;
    }

    function _runCommand(command, targetState) {
        const trimmed = (command || "").trim();
        if (!trimmed) {
            root._notifyError("Sudo Toggle", targetState ? "sudo-on command is empty" : "sudo-off command is empty");
            return;
        }

        root.isBusy = true;
        root.expectedState = targetState;
        root.fastChecksRemaining = 12;
        Quickshell.execDetached(["bash", "-lc", trimmed]);
        fastStatusTimer.restart();

        root._notifyInfo("Sudo Toggle", targetState ? "正在打开 sudo-on" : "正在关闭 sudo-on");
    }

    function toggle() {
        if (root.isBusy)
            return;

        const targetState = !root.isEnabled;
        root._runCommand(targetState ? root.onCommand : root.offCommand, targetState);
    }

    function _applyStatusText(text) {
        const clean = (text || "").trim();
        if (clean !== "on" && clean !== "off")
            return;

        const newState = clean === "on";
        const changed = root.isEnabled !== newState;
        root.isEnabled = newState;

        if (root.isBusy && root.isEnabled === root.expectedState) {
            root.isBusy = false;
            root.fastChecksRemaining = 0;
            fastStatusTimer.stop();
            root._notifyInfo("Sudo Toggle", root.isEnabled ? "sudo-on 已打开" : "sudo-on 已关闭");
        }

        if (changed)
            statusTimer.restart();
    }

    Component.onCompleted: {
        root._loadSettings();
        statusTimer.start();
        root.checkStatus();
    }

    Connections {
        target: typeof PluginService !== "undefined" ? PluginService : null
        function onPluginDataChanged(changedPluginId) {
            if (changedPluginId !== root.pluginIdValue)
                return;
            root._loadSettings();
            root.checkStatus();
        }
    }

    Process {
        id: statusProcess
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                root.isChecking = false;
                root._applyStatusText(text);
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {}
        }
    }

    Timer {
        id: statusTimer
        interval: Math.max(1000, root.checkIntervalMs)
        repeat: true
        running: false
        onTriggered: root.checkStatus()
    }

    Timer {
        id: fastStatusTimer
        interval: 1000
        repeat: true
        running: false
        onTriggered: {
            if (root.fastChecksRemaining <= 0) {
                root.isBusy = false;
                stop();
                return;
            }
            root.fastChecksRemaining--;
            root.checkStatus();
        }
    }

    popoutWidth: 320
    popoutHeight: 0

    popoutContent: Component {
        PopoutComponent {
            headerText: "Sudo Toggle"
            detailsText: root.isEnabled ? "sudo-on is active" : "sudo-on is inactive"
            showCloseButton: true

            Column {
                width: parent.width
                spacing: Theme.spacingM

                StyledRect {
                    width: parent.width
                    height: 96
                    radius: Theme.cornerRadius
                    color: Theme.withAlpha(Theme.surfaceContainerHigh, Theme.popupTransparency)
                    border.width: 1
                    border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.15)

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Theme.spacingM
                        spacing: Theme.spacingM

                        Rectangle {
                            width: 42
                            height: 42
                            radius: 21
                            color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, root.isEnabled ? 0.25 : 0.10)
                            DankIcon {
                                name: root.isEnabled ? "toggle_on" : "toggle_off"
                                size: 24
                                color: root.isEnabled ? Theme.primary : Theme.surfaceVariantText
                                anchors.centerIn: parent
                            }
                        }

                        Column {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Theme.spacingXS
                            StyledText {
                                text: root.isEnabled ? "sudo-on 已打开" : "sudo-on 已关闭"
                                color: Theme.surfaceText
                                font.pixelSize: Theme.fontSizeMedium
                                font.bold: true
                            }
                            StyledText {
                                text: root.isEnabled ? "点击可执行 sudo-off" : "点击会弹出系统授权窗口"
                                color: Theme.surfaceVariantText
                                font.pixelSize: Theme.fontSizeSmall
                                wrapMode: Text.WordWrap
                                width: parent.width
                            }
                        }
                    }
                }

                Item {
                    width: parent.width
                    height: 42
                    scale: popToggleArea.pressed ? 0.96 : (popToggleArea.containsMouse ? 1.02 : 1.0)
                    Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

                    MouseArea {
                        id: popToggleArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: root.isBusy ? Qt.BusyCursor : Qt.PointingHandCursor
                        onClicked: {
                            root.closePopout();
                            root.toggle();
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.cornerRadius
                        color: popToggleArea.containsMouse ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.15) : Qt.rgba(Theme.surfaceContainer.r, Theme.surfaceContainer.g, Theme.surfaceContainer.b, 0.4)
                        border.width: 1
                        border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, popToggleArea.containsMouse ? 0.35 : 0.18)
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: Theme.spacingS
                        DankIcon {
                            name: root.isBusy ? "hourglass_empty" : (root.isEnabled ? "toggle_off" : "toggle_on")
                            size: 18
                            color: Theme.primary
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        StyledText {
                            text: root.isBusy ? "等待状态同步" : (root.isEnabled ? "关闭" : "打开")
                            color: Theme.primary
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }

    horizontalBarPill: Component {
        Item {
            width: pillRow.implicitWidth
            height: pillRow.implicitHeight
            implicitWidth: pillRow.implicitWidth
            implicitHeight: pillRow.implicitHeight

            Row {
                id: pillRow
                spacing: Theme.spacingS

                DankIcon {
                    name: root.isBusy ? "hourglass_empty" : (root.isEnabled ? "toggle_on" : "toggle_off")
                    size: Theme.barIconSize(root.barThickness, -4)
                    color: root.isEnabled ? Theme.primary : Theme.widgetIconColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                StyledText {
                    visible: root.showLabel
                    text: root.label
                    font.pixelSize: Theme.fontSizeSmall
                    color: root.isEnabled ? Theme.primary : Theme.surfaceText
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: root.isBusy ? Qt.BusyCursor : Qt.PointingHandCursor
                onClicked: root.toggle()
            }
        }
    }

    verticalBarPill: Component {
        Item {
            width: sudoIcon.implicitWidth
            height: sudoIcon.implicitHeight
            implicitWidth: sudoIcon.implicitWidth
            implicitHeight: sudoIcon.implicitHeight

            DankIcon {
                id: sudoIcon
                name: root.isBusy ? "hourglass_empty" : (root.isEnabled ? "toggle_on" : "toggle_off")
                size: Theme.barIconSize(root.barThickness, -4)
                color: root.isEnabled ? Theme.primary : Theme.widgetIconColor
                anchors.centerIn: parent
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: root.isBusy ? Qt.BusyCursor : Qt.PointingHandCursor
                onClicked: root.toggle()
            }
        }
    }
}
