import QtQuick
import Quickshell
import qs.Common
import qs.Modules.Plugins
import qs.Services
import qs.Widgets

PluginSettings {
    id: root
    pluginId: "dmsSudoToggle"

    readonly property string defaultOnCommand: "pkexec /usr/local/bin/sudo-on-polkit"
    readonly property string defaultOffCommand: "/usr/local/bin/sudo-off"
    readonly property string defaultStatusCommand: "sudo -n test -e /etc/sudoers.d/90-sudo-on-usontong && sudo -n grep -qxF '# Managed by sudo-on/sudo-off for usontong' /etc/sudoers.d/90-sudo-on-usontong"

    Rectangle {
        width: parent.width
        height: displayGroup.implicitHeight + Theme.spacingM * 2
        color: Theme.surfaceContainer
        radius: Theme.cornerRadius
        border.color: Theme.outline
        border.width: 1
        opacity: 0.8

        Column {
            id: displayGroup
            anchors.fill: parent
            anchors.margins: Theme.spacingM
            spacing: Theme.spacingM

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "admin_panel_settings"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                StringSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "label"
                    label: "Bar label"
                    description: "Text shown next to the sudo toggle icon on horizontal bars"
                    placeholder: "sudo"
                    defaultValue: "sudo"
                }
            }

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "label"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                ToggleSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "showLabel"
                    label: "Show label"
                    description: "Show the text label on horizontal dankbar layouts"
                    defaultValue: true
                }
            }

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "notifications"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                ToggleSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "showNotifications"
                    label: "Show notifications"
                    description: "Show toast messages after triggering sudo-on or sudo-off"
                    defaultValue: false
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: commandGroup.implicitHeight + Theme.spacingM * 2
        color: Theme.surfaceContainer
        radius: Theme.cornerRadius
        border.color: Theme.outline
        border.width: 1
        opacity: 0.8

        Column {
            id: commandGroup
            anchors.fill: parent
            anchors.margins: Theme.spacingM
            spacing: Theme.spacingM

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "terminal"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                StringSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "onCommand"
                    label: "sudo-on command"
                    description: "Runs when the toggle is turned on. The default uses Polkit so the system authorization dialog can ask for your password."
                    placeholder: root.defaultOnCommand
                    defaultValue: root.defaultOnCommand
                }
            }

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "power_settings_new"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                StringSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "offCommand"
                    label: "sudo-off command"
                    description: "Runs when the toggle is turned off"
                    placeholder: root.defaultOffCommand
                    defaultValue: root.defaultOffCommand
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: statusGroup.implicitHeight + Theme.spacingM * 2
        color: Theme.surfaceContainer
        radius: Theme.cornerRadius
        border.color: Theme.outline
        border.width: 1
        opacity: 0.8

        Column {
            id: statusGroup
            anchors.fill: parent
            anchors.margins: Theme.spacingM
            spacing: Theme.spacingM

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "fact_check"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                StringSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "statusCommand"
                    label: "Status command"
                    description: "Non-interactive command used to detect the real sudo-on state"
                    placeholder: root.defaultStatusCommand
                    defaultValue: root.defaultStatusCommand
                }
            }

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "update"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                StringSetting {
                    width: parent.width - 22 - Theme.spacingM
                    settingKey: "checkIntervalMs"
                    label: "Check interval (ms)"
                    description: "How often to refresh the real status. Minimum effective interval is 1000 ms."
                    placeholder: "5000"
                    defaultValue: "5000"
                }
            }

            Row {
                width: parent.width
                spacing: Theme.spacingM
                DankIcon { name: "info"; size: 22; anchors.verticalCenter: parent.verticalCenter; opacity: 0.8 }
                StyledText {
                    width: parent.width - 22 - Theme.spacingM
                    text: "The bar state comes from the status command, not a saved toggle value. After reboot, the sudo-on cleanup service removes the sudoers rule and this widget should automatically show off."
                    color: Theme.surfaceVariantText
                    font.pixelSize: Theme.fontSizeSmall
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
