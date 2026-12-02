/*
 * Copyright 2013  Bhushan Shah <bhush94@gmail.com>
 * Copyright 2013 Sebastian Kügler <sebas@kde.org>
 * Copyright 2015 Kai Uwe Broulik <kde@privat.broulik.de>
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation; either version 2 of
 * the License or (at your option) version 3 or any later version
 * accepted by the membership of KDE e.V. (or its successor approved
 * by the membership of KDE e.V.), which shall act as a proxy
 * defined in Section 14 of version 3 of the license.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs as QtDialogs

import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils

KCMUtils.SimpleKCM {
    id: appearancePage

    signal configurationChanged

    property string cfg_fontFamily
    property alias cfg_boldText: boldCheckBox.checked
    property string cfg_timeFormat: ""
    property alias cfg_italicText: italicCheckBox.checked

    property alias cfg_showLocalTimezone: showLocalTimezone.checked
    property alias cfg_displayTimezoneAsCode: timezoneCodeRadio.checked
    property alias cfg_showSeconds: showSeconds.checked

    property alias cfg_showDate: showDate.checked
    property alias cfg_showSeparator: showSeparator.checked
    property string cfg_dateFormat: "shortDate"
    property alias cfg_use24hFormat: use24hFormat.checkState
    property alias cfg_customDateFormat: customDateFormat.text
    property alias cfg_spinboxHorizontalPercentage: spinboxHorizontalPercentage.value

    property alias cfg_backgroundColorCheckBox: backgroundColorCheckBox.checked
    property string cfg_backgroundColor: "black"

    Kirigami.FormLayout {
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Information")
        }

        QQC2.CheckBox {
            id: showDate
            text: i18n("Show date")
        }

        QQC2.CheckBox {
            id: showSeparator
            enabled: showDate.checked
            text: i18n("Show separator")
        }

        QQC2.CheckBox {
            id: showSeconds
            text: i18n("Show seconds")
        }

        QQC2.CheckBox {
            id: use24hFormat
            tristate: true
            text: i18nc("Checkbox label; means 24h clock format, without am/pm", "Use 24-hour Clock")
        }

        QQC2.CheckBox {
            id: showLocalTimezone
            text: i18n("Show local time zone")
        }

        QQC2.ButtonGroup { id: timezoneDisplayType }

        QQC2.RadioButton {
            id: timezoneCityRadio
            Kirigami.FormData.label: i18n("Display time zone as:")
            text: i18n("Time zone city")
            checked: !timezoneCodeRadio.checked
            QQC2.ButtonGroup.group: timezoneDisplayType
        }

        QQC2.RadioButton {
            id: timezoneCodeRadio
            text: i18n("Time zone code")
            QQC2.ButtonGroup.group: timezoneDisplayType
        }

        QQC2.ComboBox {
            id: dateFormat
            Kirigami.FormData.label: i18n("Date format:")
            enabled: showDate.checked
            textRole: "label"
            model: [
                {
                    'label': i18n("Long Date"),
                    'name': "longDate"
                },
                {
                    'label': i18n("Short Date"),
                    'name': "shortDate"
                },
                {
                    'label': i18n("ISO Date"),
                    'name': "isoDate"
                },
                {
                    'label': i18nc("custom date format", "Custom"),
                    'name': "custom"
                }
            ]
            currentIndex: model.findIndex(item => item.name === appearancePage.cfg_dateFormat)
            onActivated: index => appearancePage.cfg_dateFormat = model[index].name
        }

        QQC2.TextField {
            id: customDateFormat
            Layout.fillWidth: true
            visible: appearancePage.cfg_dateFormat === "custom"
            enabled: showDate.checked
        }

        QQC2.Label {
            text: i18n("<a href=\"https://doc.qt.io/qt-6/qml-qtqml-qt.html#formatDateTime-method\">Time Format Documentation</a>")
            visible: appearancePage.cfg_dateFormat === "custom"
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 16
            onLinkActivated: link => Qt.openUrlExternally(link)
            HoverHandler {
                cursorShape: parent.hoveredLink ? Qt.PointingHandCursor : Qt.ArrowCursor
            }
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Font style:")
            Layout.fillWidth: true

            QQC2.ComboBox {
                id: fontFamilyComboBox
                Layout.fillWidth: true
                Layout.minimumWidth: Kirigami.Units.gridUnit * 10
                textRole: "text"
                valueRole: "value"
                model: [{text: i18nc("Use default font", "Default"), value: ""}]
                    .concat(Qt.fontFamilies().map(font => ({text: font, value: font})))
                currentIndex: Math.max(0, indexOfValue(appearancePage.cfg_fontFamily))
                onActivated: appearancePage.cfg_fontFamily = currentValue
            }

            QQC2.Button {
                id: boldCheckBox
                icon.name: "format-text-bold"
                checkable: true
                display: QQC2.AbstractButton.IconOnly
                text: i18n("Bold text")
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }

            QQC2.Button {
                id: italicCheckBox
                icon.name: "format-text-italic"
                checkable: true
                display: QQC2.AbstractButton.IconOnly
                text: i18n("Italic text")
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
        }

        RowLayout {
            QQC2.SpinBox {
                id: spinboxHorizontalPercentage
                from: 30
                to: 100
                value: 90
                stepSize: 5
            }
            QQC2.Label {
                text: i18n("% Height percentage of horizontal panel")
            }
        }

        RowLayout {
            QQC2.CheckBox {
                id: backgroundColorCheckBox
                text: i18n("Color of text:")
            }

            QQC2.Button {
                id: colorButton
                implicitWidth: Kirigami.Units.gridUnit * 2
                enabled: backgroundColorCheckBox.checked
                opacity: backgroundColorCheckBox.checked ? 1 : 0.5
                Accessible.name: i18n("Color of text:")
                onClicked: colorDialog.open()

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.smallSpacing
                    border.color: "lightgray"
                    border.width: 1
                    radius: 4
                    color: appearancePage.cfg_backgroundColor
                }
            }

            QtDialogs.ColorDialog {
                id: colorDialog
                title: i18n("Select Background Color")
                selectedColor: appearancePage.cfg_backgroundColor
                onAccepted: appearancePage.cfg_backgroundColor = selectedColor
            }
        }
    }
}
