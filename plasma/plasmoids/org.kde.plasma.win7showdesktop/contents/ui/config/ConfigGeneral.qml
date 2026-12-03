import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.kquickcontrols as KQuickControls
import org.kde.plasma.plasmoid

import ".."

KCMUtils.SimpleKCM {
	id: page

	property alias cfg_size: sizeSpinBox.value
	property string cfg_edgeColor
	property string cfg_hoveredColor
	property string cfg_pressedColor

	property string cfg_click_action: 'showdesktop'
	property alias cfg_click_command: click_command.text

	property string cfg_mousewheel_action: 'run_commands'
	property alias cfg_mousewheel_up: mousewheel_up.text
	property alias cfg_mousewheel_down: mousewheel_down.text

	property alias cfg_peekingEnabled: peekingEnabled.checked
	property alias cfg_peekingThreshold: peekingThreshold.value

	AppletConfig {
		id: config
	}

	function setClickCommand(command) {
		cfg_click_action = 'run_command'
		cfg_click_command = command
	}

	function setMouseWheelCommands(up, down) {
		cfg_mousewheel_action = 'run_commands'
		cfg_mousewheel_up = up
		cfg_mousewheel_down = down
	}

	// An empty config value means "follow the theme"
	component ConfigColor: RowLayout {
		id: configColor
		property string configKey
		property color defaultColor

		KQuickControls.ColorButton {
			dialogTitle: configColor.Kirigami.FormData.label
			showAlphaChannel: true
			color: page["cfg_" + configColor.configKey] || configColor.defaultColor
			onAccepted: color => page["cfg_" + configColor.configKey] = color.toString()
		}
		QQC2.ToolButton {
			icon.name: "edit-reset"
			enabled: page["cfg_" + configColor.configKey] !== ""
			onClicked: page["cfg_" + configColor.configKey] = ""
			display: QQC2.AbstractButton.IconOnly
			text: i18n("Default")
			QQC2.ToolTip.text: text
			QQC2.ToolTip.visible: hovered
		}
	}

	Kirigami.FormLayout {
		Item {
			Kirigami.FormData.isSection: true
			Kirigami.FormData.label: i18n("Look")
		}

		QQC2.SpinBox {
			id: sizeSpinBox
			Kirigami.FormData.label: i18n("Size:")
			from: 1
			to: 2147483647
			textFromValue: (value, locale) => i18n("%1px", value)
			valueFromText: (text, locale) => parseInt(text)
		}

		ConfigColor {
			Kirigami.FormData.label: i18n("Edge Color:")
			configKey: "edgeColor"
			defaultColor: config.defaultEdgeColor
		}

		ConfigColor {
			Kirigami.FormData.label: i18n("Hovered Color:")
			configKey: "hoveredColor"
			defaultColor: config.defaultHoveredColor
		}

		ConfigColor {
			Kirigami.FormData.label: i18n("Pressed Color:")
			configKey: "pressedColor"
			defaultColor: config.defaultPressedColor
		}

		Item {
			Kirigami.FormData.isSection: true
			Kirigami.FormData.label: i18n("Click")
		}

		QQC2.ButtonGroup { id: clickGroup }

		QQC2.RadioButton {
			QQC2.ButtonGroup.group: clickGroup
			checked: cfg_click_action == 'showdesktop'
			text: i18nd("plasma_applet_org.kde.plasma.showdesktop", "Show Desktop")
			onClicked: cfg_click_action = 'showdesktop'
		}

		QQC2.RadioButton {
			QQC2.ButtonGroup.group: clickGroup
			checked: cfg_click_action == 'minimizeall'
			text: i18ndc("plasma_applet_org.kde.plasma.showdesktop", "@action", "Minimize All Windows")
			onClicked: cfg_click_action = 'minimizeall'
		}

		QQC2.RadioButton {
			QQC2.ButtonGroup.group: clickGroup
			checked: cfg_click_action == 'run_command'
			text: i18n("Run Command")
			onClicked: cfg_click_action = 'run_command'
		}

		QQC2.TextField {
			id: click_command
			Layout.fillWidth: true
			Layout.leftMargin: Kirigami.Units.gridUnit
		}

		QQC2.Button {
			text: i18nd("kwin_effects", "Toggle Present Windows (All desktops)")
			onClicked: setClickCommand('qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut "ExposeAll"')
		}
		QQC2.Button {
			text: i18nd("kwin_effects", "Toggle Present Windows (Current desktop)")
			onClicked: setClickCommand('qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut "Expose"')
		}
		QQC2.Button {
			text: i18nd("kwin_effects", "Toggle Present Windows (Window class)")
			onClicked: setClickCommand('qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut "ExposeClass"')
		}

		Item {
			Kirigami.FormData.isSection: true
			Kirigami.FormData.label: i18n("Mouse Wheel")
		}

		QQC2.TextField {
			id: mousewheel_up
			Kirigami.FormData.label: i18n("Scroll Up:")
			Layout.fillWidth: true
		}

		QQC2.TextField {
			id: mousewheel_down
			Kirigami.FormData.label: i18n("Scroll Down:")
			Layout.fillWidth: true
		}

		QQC2.Button {
			text: i18n("Volume (No UI) (amixer)")
			onClicked: setMouseWheelCommands('amixer -q sset Master 10%+', 'amixer -q sset Master 10%-')
		}
		QQC2.Button {
			text: i18n("Volume (UI) (qdbus)")
			onClicked: setMouseWheelCommands('qdbus6 org.kde.kglobalaccel /component/kmix invokeShortcut "increase_volume"',
			                                 'qdbus6 org.kde.kglobalaccel /component/kmix invokeShortcut "decrease_volume"')
		}
		QQC2.Button {
			text: i18n("Switch Desktop (qdbus)")
			onClicked: setMouseWheelCommands('qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut "Switch One Desktop to the Left"',
			                                 'qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut "Switch One Desktop to the Right"')
		}

		Item {
			Kirigami.FormData.isSection: true
			Kirigami.FormData.label: i18n("Peek")
		}

		QQC2.CheckBox {
			id: peekingEnabled
			Kirigami.FormData.label: i18n("Show desktop on hover:")
			text: i18n("Enable")
		}

		QQC2.SpinBox {
			id: peekingThreshold
			Kirigami.FormData.label: i18n("Peek threshold:")
			enabled: peekingEnabled.checked
			from: 0
			to: 2147483647
			stepSize: 50
			textFromValue: (value, locale) => i18n("%1ms", value)
			valueFromText: (text, locale) => parseInt(text)
		}

		QQC2.Label {
			text: i18n("<b>Version:</b> %1", Plasmoid.metaData.version)
			opacity: 0.6
		}
	}
}
