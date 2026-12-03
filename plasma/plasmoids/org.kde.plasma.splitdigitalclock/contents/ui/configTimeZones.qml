/*
 * Copyright 2013 Kai Uwe Broulik <kde@privat.broulik.de>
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

import org.kde.plasma.private.digitalclock
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils

KCMUtils.ScrollViewKCM {
    id: timeZonesPage

    property alias cfg_selectedTimeZones: timeZones.selectedTimeZones
    property alias cfg_wheelChangesTimezone: enableWheelCheckBox.checked

    TimeZoneModel {
        id: timeZones

        onSelectedTimeZonesChanged: {
            if (selectedTimeZones.length == 0) {
                messageWidget.visible = true;

                timeZones.selectLocalTimeZone();
            }
        }
    }

    header: ColumnLayout {
        Kirigami.InlineMessage {
            id: messageWidget
            Layout.fillWidth: true
            type: Kirigami.MessageType.Warning
            showCloseButton: true
            text: i18n("At least one time zone needs to be enabled. 'Local' was enabled automatically.")
        }

        Kirigami.SearchField {
            id: filter
            Layout.fillWidth: true
            placeholderText: i18n("Search Time Zones")
        }
    }

    view: ListView {
        id: timeZoneView
        clip: true
        reuseItems: true

        model: TimeZoneFilterProxy {
            sourceModel: timeZones
            filterString: filter.text
        }

        delegate: QQC2.CheckDelegate {
            required property var model
            width: ListView.view.width
            checked: model.checked
            text: model.city
            onToggled: {
                //needed for model's setData to be called
                model.checked = checked;
            }

            contentItem: Kirigami.TitleSubtitle {
                title: model.city
                subtitle: [model.region, model.comment].filter(part => part).join(" · ")
            }
        }
    }

    footer: QQC2.CheckBox {
        id: enableWheelCheckBox
        text: i18n("Switch time zone with mouse wheel")
    }
}
