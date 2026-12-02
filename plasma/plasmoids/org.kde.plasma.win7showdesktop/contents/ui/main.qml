/*
	Copyright (C) 2019 Chris Holland <zrenfire@gmail.com>
	Copyright (C) 2014 Ashish Madeti <ashishmadeti@gmail.com>

	This program is free software; you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation; either version 2 of the License, or
	(at your option) any later version.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License along
	with this program; if not, write to the Free Software Foundation, Inc.,
	51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.kwindowsystem

import org.kde.draganddrop as DragAndDrop
import org.kde.taskmanager as TaskManager

PlasmoidItem {
	id: widget

	Layout.minimumWidth: Layout.maximumWidth
	Layout.minimumHeight: Layout.maximumHeight

	readonly property bool isWidgetUnlocked: Plasmoid.containment.corona.editMode

	//---
	property int iconSize: Kirigami.Units.iconSizes.smallMedium
	property int size: {
		if (isWidgetUnlocked) {
			return iconSize
		} else {
			return Math.max(1, Plasmoid.configuration.size)
		}
	}

	AppletConfig {
		id: config
	}

	//---
	state: {
		if (Plasmoid.formFactor == PlasmaCore.Types.Vertical) return "vertical"
		if (Plasmoid.formFactor == PlasmaCore.Types.Horizontal) return "horizontal"
		return "square"
	}

	states: [
		State { name: "square"
			PropertyChanges {
				target: widget
				Layout.minimumWidth: Kirigami.Units.iconSizes.medium
				Layout.minimumHeight: Kirigami.Units.iconSizes.medium
				Layout.maximumWidth: -1
				Layout.maximumHeight: -1
				iconSize: Kirigami.Units.iconSizes.medium
			}
			PropertyChanges {
				target: buttonRect
				y: 0
				x: 0
				width: widget.width
				height: widget.height
			}
			PropertyChanges {
				target: edgeLine
				color: "transparent"
				anchors.fill: edgeLine.parent
				border.color: config.edgeColor
			}
		},
		State { name: "vertical" // ...panel (fat short button)
			// Assume it's on the bottom. Breeze has margins of top=4 right=5 bottom=1 left=N/A
			PropertyChanges {
				target: widget
				Layout.maximumWidth: widget.width
				Layout.maximumHeight: widget.size // size + bottomMargin = totalHeight
				iconSize: Math.min(widget.width, Kirigami.Units.iconSizes.smallMedium)
			}
			PropertyChanges {
				target: buttonRect
				rightMargin: 5
				bottomMargin: 5
			}
			PropertyChanges {
				target: edgeLine
				height: 1
			}
			AnchorChanges {
				target: edgeLine
				anchors.left: edgeLine.parent.left
				anchors.top: edgeLine.parent.top
				anchors.right: edgeLine.parent.right
			}
		},
		State { name: "horizontal" // ...panel (thin tall button)
			// Assume it's on the right. Breeze has margins of top=4 right=5 bottom=1 left=N/A
			PropertyChanges {
				target: widget
				Layout.maximumWidth: widget.size // size + rightMargin = totalWidth
				Layout.maximumHeight: widget.height
				iconSize: Math.min(widget.height, Kirigami.Units.iconSizes.smallMedium)
			}
			PropertyChanges {
				target: buttonRect
				topMargin: 4
				rightMargin: 5
				bottomMargin: 3
			}
			PropertyChanges {
				target: edgeLine
				width: 1
			}
			AnchorChanges {
				target: edgeLine
				anchors.left: edgeLine.parent.left
				anchors.top: edgeLine.parent.top
				anchors.bottom: edgeLine.parent.bottom
			}
		}
	]

	preferredRepresentation: fullRepresentation
	Plasmoid.onActivated: widget.performClick()

	function performClick() {
		if (Plasmoid.configuration.click_action == 'minimizeall') {
			minimizeAll.toggleActive()
		} else if (Plasmoid.configuration.click_action == 'run_command') {
			widget.exec(Plasmoid.configuration.click_command)
		} else { // Default: showdesktop
			showdesktop.showingDesktop = !showdesktop.showingDesktop
		}
	}

	function performMouseWheelUp() {
		widget.exec(Plasmoid.configuration.mousewheel_up)
	}

	function performMouseWheelDown() {
		widget.exec(Plasmoid.configuration.mousewheel_down)
	}

	//--- ShowDesktop
	QtObject {
		id: showdesktop

		property bool showingDesktop: KWindowSystem.showingDesktop
		onShowingDesktopChanged: KWindowSystem.showingDesktop = showingDesktop

		property bool isPeeking: false
		onIsPeekingChanged: {
			if (isPeeking) {
				showingDesktop = true
			}
		}

		function initPeeking() {
			if (!showingDesktop) {
				if (Plasmoid.configuration.peekingEnabled) {
					peekTimer.restart()
				}
			}
		}

		function cancelPeek() {
			peekTimer.stop()
			if (isPeeking) {
				isPeeking = false
				showingDesktop = false
			}
		}
	}

	Connections {
		target: KWindowSystem
		function onShowingDesktopChanged() {
			showdesktop.showingDesktop = KWindowSystem.showingDesktop
		}
	}

	//--- MinimizeAll
	QtObject {
		id: minimizeAll
		property bool active: false
		property var minimizedClients: [] //list of persistentmodelindexes from task manager model of clients minimised by us

		property var taskModel: TaskManager.TasksModel {
			id: tasksModel
			sortMode: TaskManager.TasksModel.SortDisabled
			groupMode: TaskManager.TasksModel.GroupDisabled
		}
		property var taskModelConnection: Connections {
			target: tasksModel
			enabled: minimizeAll.active

			function onActiveTaskChanged() {
				if (tasksModel.activeTask.valid) { //to suppress changing focus to non windows, such as the desktop
					minimizeAll.active = false
					minimizeAll.minimizedClients = []
				}
			}
			function onVirtualDesktopChanged() { minimizeAll.deactivate() }
			function onActivityChanged() { minimizeAll.deactivate() }
		}

		function activate() {
			var clients = []
			for (var i = 0; i < tasksModel.count; i++) {
				var idx = tasksModel.makeModelIndex(i)
				if (!tasksModel.data(idx, TaskManager.AbstractTasksModel.IsMinimized)) {
					tasksModel.requestToggleMinimized(idx)
					clients.push(tasksModel.makePersistentModelIndex(i))
				}
			}
			minimizedClients = clients
			active = true
		}

		function deactivate() {
			active = false;
			for (var i = 0; i < minimizedClients.length; i++) {
				var idx = minimizedClients[i]
				//client deleted, do nothing
				if (!idx.valid) {
					continue
				}
				//if the user has restored it already, do nothing
				if (!tasksModel.data(idx, TaskManager.AbstractTasksModel.IsMinimized)) {
					continue
				}
				tasksModel.requestToggleMinimized(idx)
			}
			minimizedClients = []
		}

		function toggleActive() {
			if (active) {
				deactivate()
			} else {
				activate()
			}
		}
	}
	//---

	Timer {
		id: peekTimer
		interval: Plasmoid.configuration.peekingThreshold
		onTriggered: {
			showdesktop.isPeeking = true
		}
	}

	Rectangle {
		id: buttonRect
		color: "transparent"

		property int topMargin: 0
		property int rightMargin: 0
		property int bottomMargin: 0
		property int leftMargin: 0

		y: -topMargin
		x: -leftMargin
		width: leftMargin + widget.width + rightMargin
		height: topMargin + widget.height + bottomMargin

		Item {
			anchors.fill: parent

			Rectangle {
				id: surfaceHovered
				anchors.fill: parent
				anchors.topMargin: 1
				color: config.hoveredColor
				opacity: 0
			}

			Rectangle {
				id: surfacePressed
				anchors.fill: parent
				anchors.topMargin: 1
				color: config.pressedColor
				opacity: 0
			}

			Rectangle {
				id: edgeLine
				color: "transparent"
				border.color: config.edgeColor
				border.width: 1
			}

			state: {
				if (control.containsPress) return "pressed"
				if (control.containsMouse) return "hovered"
				return "normal"
			}

			states: [
				State { name: "normal" },
				State { name: "hovered"
					PropertyChanges {
						target: surfaceHovered
						opacity: 1
					}
				},
				State { name: "pressed"
					PropertyChanges {
						target: surfacePressed
						opacity: 1
					}
				}
			]

			transitions: [
				Transition {
					to: "normal"
					//Cross fade from pressed to normal
					ParallelAnimation {
						NumberAnimation { target: surfaceHovered; property: "opacity"; to: 0; duration: 100 }
						NumberAnimation { target: surfacePressed; property: "opacity"; to: 0; duration: 100 }
					}
				}
			]

			MouseArea {
				id: control
				anchors.fill: parent
				hoverEnabled: true
				onClicked: {
					if (showdesktop.isPeeking && showdesktop.showingDesktop) {
						showdesktop.isPeeking = false
					} else {
						peekTimer.stop()
						widget.performClick()
					}
				}
				onEntered: showdesktop.initPeeking()
				onExited: showdesktop.cancelPeek()

				// org.kde.plasma.volume
				property int wheelDelta: 0
				onWheel: wheel => {
					var delta = wheel.angleDelta.y || wheel.angleDelta.x
					wheelDelta += delta
					// Magic number 120 for common "one click"
					// See: https://doc.qt.io/qt-6/qml-qtquick-wheelevent.html#angleDelta-prop
					while (wheelDelta >= 120) {
						wheelDelta -= 120
						widget.performMouseWheelUp()
					}
					while (wheelDelta <= -120) {
						wheelDelta += 120
						widget.performMouseWheelDown()
					}
					wheel.accepted = true
				}
			}

			DragAndDrop.DropArea {
				anchors.fill: parent
				onDragEnter: event => {
					showdesktop.showingDesktop = true
				}
			}
		}
	}

	Kirigami.Icon {
		anchors.centerIn: parent
		visible: widget.isWidgetUnlocked
		source: "transform-move"
		width: Kirigami.Units.iconSizes.smallMedium
		height: Kirigami.Units.iconSizes.smallMedium
	}

	// org.kde.plasma.mediacontrollercompact
	P5Support.DataSource {
		id: executeSource
		engine: "executable"
		connectedSources: []
		onNewData: sourceName => {
			//we get new data when the process finished, so we can remove it
			disconnectSource(sourceName)
		}
	}
	function exec(cmd) {
		//Note: we assume that 'cmd' is executed quickly so that a previous call
		//with the same 'cmd' has already finished (otherwise no new cmd will be
		//added because it is already in the list)
		if (cmd) {
			executeSource.connectSource(cmd)
		}
	}

	Plasmoid.contextualActions: [
		PlasmaCore.Action {
			text: i18n("Toggle Edit Mode")
			icon.name: "document-edit"
			onTriggered: Plasmoid.containment.corona.editMode = !Plasmoid.containment.corona.editMode
		},
		PlasmaCore.Action {
			text: i18nd("plasma_applet_org.kde.plasma.showdesktop", "Show Desktop")
			icon.name: "user-desktop"
			onTriggered: showdesktop.showingDesktop = true
		},
		PlasmaCore.Action {
			text: i18ndc("plasma_applet_org.kde.plasma.showdesktop", "@action", "Minimize All Windows")
			icon.name: "user-desktop"
			onTriggered: minimizeAll.toggleActive()
		}
	]
}
