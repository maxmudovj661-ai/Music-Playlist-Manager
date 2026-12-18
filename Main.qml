import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    visible: true
    width: 1440
    height: 900
    minimumWidth: 1120
    minimumHeight: 780
    title: "RSA Security"
    color: "#070A1B"

    // 0 = Bosh sahifa, 1 = Kalitlar, 2 = Shifrlash, 3 = Deshifrlash, 4 = Elektron imzo
    property int currentPage: 0
    property string resultText: "RSA Security tizimiga xush kelibsiz. Boshlash uchun kalit yarating."
    property string encResult: ""
    property string decResult: ""
    property string signResult: ""
    property bool textMode: false        // false = son, true = matn

    onTextModeChanged: {
        encResult = ""
        decResult = ""
        messageField.text = textMode ? "Salom" : "65"
        cipherField.text = textMode ? "" : "2790"
    }
    property int verifyState: 0          // 0 = noma'lum, 1 = haqiqiy, 2 = haqiqiy emas

    readonly property color primaryText: "#F3F5FF"
    readonly property color secondaryText: "#AAB5D5"
    readonly property color mutedText: "#7886AD"
    readonly property color cyan: "#16C8FF"
    readonly property color purple: "#A45BFF"
    readonly property string mono: Qt.platform.os === "windows" ? "Consolas" : "monospace"

    readonly property var pages: [
        ["Bosh sahifa", "⌂"],
        ["Kalitlar", "⚿"],
        ["Shifrlash", "lock"],
        ["Deshifrlash", "unlock"],
        ["Elektron imzo", "✎"]
    ]

    function extract(text, re) {
        var m = text.match(re)
        return m ? m[1] : ""
    }

    // Kalitlar qayta yaratilganda eski natijalar tozalanadi
    Connections {
        target: rsa
        function onKeysChanged() {
            window.encResult = ""
            window.decResult = ""
            window.signResult = ""
            window.verifyState = 0
        }
    }

    // ------------------------------------------------------------------
    // Fon
    // ------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#090D25" }
            GradientStop { position: 0.48; color: "#050817" }
            GradientStop { position: 1.0; color: "#090820" }
        }
    }

    Canvas {
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            var w = width, h = height
            ctx.clearRect(0, 0, w, h)

            function glow(x, y, r, c) {
                var g = ctx.createRadialGradient(x, y, 0, x, y, r)
                g.addColorStop(0, c)
                g.addColorStop(1, "rgba(0,0,0,0)")
                ctx.fillStyle = g
                ctx.fillRect(0, 0, w, h)
            }
            glow(w * 0.12, h * 0.02, w * 0.42, "rgba(38,75,210,0.24)")
            glow(w * 0.96, h * 0.30, w * 0.40, "rgba(112,40,220,0.22)")
            glow(w * 0.55, h * 1.05, w * 0.45, "rgba(0,130,255,0.16)")

            // nozik nuqtali setka
            ctx.fillStyle = "rgba(140,170,255,0.07)"
            for (var x = 20; x < w; x += 30)
                for (var y = 20; y < h; y += 30)
                    ctx.fillRect(x, y, 1.5, 1.5)
        }
    }

    // ------------------------------------------------------------------
    // Qayta ishlatiladigan komponentlar
    // ------------------------------------------------------------------
    // Qulf ikonkasi: open = false -> yopiq qulf, open = true -> ochiq qulf
    component LockIcon: Canvas {
        id: lk
        property bool open: false
        property color tint: "#FFFFFF"
        width: 16
        height: 18
        onTintChanged: requestPaint()
        onOpenChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = lk.tint
            ctx.fillStyle = lk.tint
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"

            // tanasi
            ctx.beginPath()
            ctx.roundedRect(1.5, 8.5, 13, 8.5, 2, 2)
            ctx.fill()

            // dastasi
            ctx.beginPath()
            if (lk.open) {
                ctx.moveTo(3.8, 8.5)
                ctx.lineTo(3.8, 5)
                ctx.arc(8.3, 5, 4.5, Math.PI, 0, false)
                ctx.lineTo(12.8, 4)
            } else {
                ctx.moveTo(3.8, 8.5)
                ctx.lineTo(3.8, 5.5)
                ctx.arc(8, 5.5, 4.2, Math.PI, 0, false)
                ctx.lineTo(12.2, 8.5)
            }
            ctx.stroke()

            // kalit teshigi
            ctx.fillStyle = "#0A1029"
            ctx.beginPath()
            ctx.arc(8, 12.2, 1.4, 0, Math.PI * 2, false)
            ctx.fill()
        }
    }

    component ModeSwitch: Rectangle {
        Layout.preferredHeight: 40
        Layout.preferredWidth: 204
        radius: 20
        color: "#7A0A1029"
        border.width: 1
        border.color: "#3A4C7A"
        Row {
            anchors.centerIn: parent
            spacing: 4
            Repeater {
                model: ["Son", "Matn"]
                delegate: Button {
                    id: mb
                    readonly property bool sel: window.textMode === (index === 1)
                    width: 96
                    height: 32
                    onClicked: window.textMode = (index === 1)
                    background: Rectangle {
                        radius: 16
                        color: mb.sel ? "#B32C67D5" : (mb.hovered ? "#442A3B70" : "transparent")
                        border.width: mb.sel ? 1 : 0
                        border.color: "#6B75DFFF"
                    }
                    contentItem: Text {
                        text: modelData
                        color: mb.sel ? "#FFFFFF" : "#C4CDE6"
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }

    component Card: Rectangle {
        radius: 20
        color: "#B30C1535"
        border.width: 1
        border.color: "#4D5A8DDA"
    }

    component Field: ColumnLayout {
        id: fld
        property string label: ""
        property string placeholder: ""
        property bool numeric: true
        property alias text: edit.text
        Layout.fillWidth: true
        spacing: 6

        RegularExpressionValidator { id: numValidator; regularExpression: /^[0-9]{0,18}$/ }

        Text { text: fld.label; color: "#AAB5D5"; font.pixelSize: 12 }
        TextField {
            id: edit
            Layout.fillWidth: true
            implicitHeight: 48
            color: "#F0F4FF"
            font.pixelSize: 15
            leftPadding: 14
            rightPadding: 14
            selectByMouse: true
            placeholderText: fld.placeholder
            placeholderTextColor: "#7F8CB2"
            selectionColor: "#168DFF"
            inputMethodHints: fld.numeric ? Qt.ImhDigitsOnly : Qt.ImhNone
            validator: fld.numeric ? numValidator : null
            background: Rectangle {
                radius: 12
                color: "#9B0A1029"
                border.width: edit.activeFocus ? 1.5 : 1
                border.color: edit.activeFocus ? "#19BFFF" : "#4C5C91"
            }
        }
    }

    component PrimaryBtn: Button {
        id: btn
        Layout.fillWidth: true
        implicitHeight: 48
        opacity: enabled ? 1 : 0.4
        background: Rectangle {
            radius: 12
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: btn.hovered ? "#139BF0" : "#087FCF" }
                GradientStop { position: 1; color: btn.hovered ? "#8D5CF5" : "#7543E8" }
            }
            border.width: 1
            border.color: "#6A9BFF"
        }
        contentItem: Text {
            text: btn.text
            color: "white"
            font.pixelSize: 14
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component GhostBtn: Button {
        id: gbtn
        Layout.fillWidth: true
        implicitHeight: 40
        opacity: enabled ? 1 : 0.4
        background: Rectangle {
            radius: 11
            color: gbtn.hovered ? "#552A3B70" : "#33202D50"
            border.width: 1
            border.color: "#5276BFFF"
        }
        contentItem: Text {
            text: gbtn.text
            color: "#CFE2FF"
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component PageHead: ColumnLayout {
        id: ph
        property string title: ""
        property string subtitle: ""
        spacing: 4
        Text { text: ph.title; color: "#F3F5FF"; font.pixelSize: 28; font.bold: true }
        Text { text: ph.subtitle; color: "#AAB5D5"; font.pixelSize: 13 }
    }

    component Notice: Card {
        id: nt
        signal go()
        Layout.fillWidth: true
        Layout.preferredHeight: 54
        radius: 14
        color: "#33A45BFF"
        border.color: "#80A45BFF"
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 10
            spacing: 12
            Text {
                text: "Avval RSA kalitlarini yarating — shundan keyin bu bo‘lim ishlaydi."
                color: "#E6D9FF"
                font.pixelSize: 13
                Layout.fillWidth: true
            }
            GhostBtn {
                Layout.fillWidth: false
                implicitWidth: 170
                implicitHeight: 34
                text: "Kalitlarga o‘tish"
                onClicked: nt.go()
            }
        }
    }

    component Stat: Card {
        id: st
        property string title: ""
        property string value: "—"
        property color accent: "#16C8FF"
        Layout.fillWidth: true
        Layout.preferredHeight: 82
        radius: 16
        Rectangle {
            width: 3
            height: parent.height - 30
            radius: 2
            color: st.accent
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
        }
        Column {
            anchors.left: parent.left
            anchors.leftMargin: 30
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text { text: st.title; color: "#8293C0"; font.pixelSize: 12 }
            Text {
                text: st.value
                width: st.width - 46
                elide: Text.ElideRight
                color: "#F3F5FF"
                font.pixelSize: 22
                font.bold: true
            }
        }
    }

    component KeyCard: Card {
        id: kc
        property string title: ""
        property string value: "—"
        property string note: ""
        property color accent: "#16C8FF"
        Layout.fillWidth: true
        Layout.preferredHeight: 190
        border.color: Qt.rgba(accent.r, accent.g, accent.b, 0.55)
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 8
            Row {
                spacing: 8
                Rectangle { width: 9; height: 9; radius: 5; color: kc.accent; anchors.verticalCenter: parent.verticalCenter }
                Text { text: kc.title; color: kc.accent; font.pixelSize: 14; font.bold: true }
            }
            Text {
                text: kc.value
                Layout.fillWidth: true
                elide: Text.ElideRight
                color: "#F3F5FF"
                font.pixelSize: 30
                font.bold: true
                font.family: window.mono
            }
            Text {
                text: kc.note
                Layout.fillWidth: true
                color: "#AAB5D5"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
            Item { Layout.fillHeight: true }
        }
    }

    // ------------------------------------------------------------------
    // Asosiy maket
    // ------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 14

        // ---- Yuqori navigatsiya (yon panel o‘rniga) ----
        Card {
            Layout.fillWidth: true
            Layout.preferredHeight: 66
            radius: 33
            color: "#B00C1535"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 20
                spacing: 12

                Rectangle {
                    width: 42
                    height: 42
                    radius: 21
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#087FCF" }
                        GradientStop { position: 1; color: "#7543E8" }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "R"
                        color: "white"
                        font.pixelSize: 22
                        font.bold: true
                    }
                }
                Column {
                    spacing: 1
                    Text { text: "RSA Security"; color: primaryText; font.pixelSize: 16; font.bold: true }
                    Text { text: "Kriptografik to‘plam"; color: mutedText; font.pixelSize: 11 }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredHeight: 46
                    Layout.preferredWidth: navRow.width + 8
                    radius: 23
                    color: "#7A0A1029"
                    border.width: 1
                    border.color: "#3A4C7A"

                    Row {
                        id: navRow
                        anchors.centerIn: parent
                        spacing: 4
                        Repeater {
                            model: window.pages
                            delegate: Button {
                                id: navBtn
                                readonly property bool selected: window.currentPage === index
                                width: 132
                                height: 38
                                onClicked: window.currentPage = index
                                background: Rectangle {
                                    radius: 19
                                    color: navBtn.selected ? "#B32C67D5"
                                        : (navBtn.hovered ? "#442A3B70" : "transparent")
                                    border.width: navBtn.selected ? 1 : 0
                                    border.color: "#6B75DFFF"
                                }
                                contentItem: Row {
                                    spacing: 7
                                    anchors.centerIn: parent
                                    Text {
                                        visible: modelData[1] !== "lock" && modelData[1] !== "unlock"
                                        text: modelData[1]
                                        color: navBtn.selected ? "#FFFFFF" : "#8FA0CF"
                                        font.pixelSize: 15
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    LockIcon {
                                        visible: modelData[1] === "lock" || modelData[1] === "unlock"
                                        open: modelData[1] === "unlock"
                                        tint: navBtn.selected ? "#FFFFFF" : "#8FA0CF"
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: modelData[0]
                                        color: navBtn.selected ? "#FFFFFF" : "#C4CDE6"
                                        font.pixelSize: 13
                                        font.weight: navBtn.selected ? Font.DemiBold : Font.Normal
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // Kalit holati
                Rectangle {
                    Layout.preferredHeight: 38
                    Layout.preferredWidth: statusRow.width + 28
                    radius: 19
                    color: rsa.keysReady ? "#2216C880" : "#22FFB020"
                    border.width: 1
                    border.color: rsa.keysReady ? "#6016C880" : "#60FFB020"
                    Row {
                        id: statusRow
                        anchors.centerIn: parent
                        spacing: 8
                        Rectangle {
                            width: 9
                            height: 9
                            radius: 5
                            color: rsa.keysReady ? "#27E39A" : "#FFB020"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: rsa.keysReady ? "Kalitlar tayyor  ·  n = " + rsa.nValue : "Kalit yaratilmagan"
                            color: rsa.keysReady ? "#B8F5DC" : "#FFE0A3"
                            font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }

        // ---- Sahifalar ----
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: window.currentPage

            // ==============================================================
            // 0. Bosh sahifa
            // ==============================================================
            Item {
                RowLayout {
                    anchors.fill: parent
                    anchors.topMargin: 6
                    spacing: 28

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        spacing: 14

                        Text {
                            text: "RSA Security"
                            color: primaryText
                            font.pixelSize: 58
                            font.bold: true
                            font.letterSpacing: -1
                        }
                        Text {
                            text: "RSA kriptotizimi va elektron raqamli imzo tizimi. Kalit yarating, xabarni shifrlang va imzolang — hammasi bitta oynada."
                            color: secondaryText
                            font.pixelSize: 15
                            lineHeight: 1.25
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                            Layout.maximumWidth: 560
                        }

                        Card {
                            Layout.fillWidth: true
                            Layout.maximumWidth: 560
                            Layout.preferredHeight: 214
                            Layout.topMargin: 10
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 20
                                spacing: 10
                                Text { text: "Asosiy formulalar"; color: cyan; font.pixelSize: 14; font.bold: true }
                                Repeater {
                                    model: [
                                        ["Shifrlash", "C ≡ Mᵉ (mod n)"],
                                        ["Deshifrlash", "M ≡ Cᵈ (mod n)"],
                                        ["Imzo yaratish", "S ≡ Mᵈ (mod n)"],
                                        ["Imzoni tekshirish", "M ≡ Sᵉ (mod n)"]
                                    ]
                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        Text { text: modelData[0]; color: secondaryText; font.pixelSize: 13; Layout.preferredWidth: 150 }
                                        Text { text: modelData[1]; color: primaryText; font.pixelSize: 17; font.family: window.mono }
                                    }
                                }
                            }
                        }

                        Button {
                            id: startBtn
                            Layout.topMargin: 6
                            implicitWidth: 230
                            implicitHeight: 50
                            text: "Kalit yaratishdan boshlash"
                            onClicked: window.currentPage = 1
                            background: Rectangle {
                                radius: 14
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0; color: startBtn.hovered ? "#139BF0" : "#087FCF" }
                                    GradientStop { position: 1; color: startBtn.hovered ? "#8D5CF5" : "#7543E8" }
                                }
                                border.width: 1
                                border.color: "#6A9BFF"
                            }
                            contentItem: Text {
                                text: startBtn.text
                                color: "white"
                                font.pixelSize: 14
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }

                    // O‘ng tomon: ish tartibi
                    Card {
                        Layout.preferredWidth: 520
                        Layout.fillHeight: true
                        Layout.bottomMargin: 2

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 24
                            spacing: 14

                            Text { text: "Ish tartibi"; color: primaryText; font.pixelSize: 20; font.bold: true }

                            Repeater {
                                model: [
                                    ["Kalit yaratish", "p, q va e qiymatlaridan ochiq hamda yopiq kalit hosil qilinadi.", 1],
                                    ["Shifrlash", "Xabar ochiq kalit (e, n) bilan shifrlanadi.", 2],
                                    ["Deshifrlash", "Shifrmatn yopiq kalit d yordamida asl holiga qaytariladi.", 3],
                                    ["Elektron imzo", "Yopiq kalit bilan imzolanadi, ochiq kalit bilan tekshiriladi.", 4]
                                ]
                                delegate: Item {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 88

                                    Rectangle {
                                        visible: index < 3
                                        x: 21
                                        y: 46
                                        width: 2
                                        height: 56
                                        gradient: Gradient {
                                            GradientStop { position: 0; color: "#8016C8FF" }
                                            GradientStop { position: 1; color: "#80A45BFF" }
                                        }
                                    }
                                    Rectangle {
                                        width: 44
                                        height: 44
                                        radius: 22
                                        gradient: Gradient {
                                            GradientStop { position: 0; color: "#087FCF" }
                                            GradientStop { position: 1; color: "#7543E8" }
                                        }
                                        Text {
                                            anchors.centerIn: parent
                                            text: index + 1
                                            color: "white"
                                            font.pixelSize: 18
                                            font.bold: true
                                        }
                                    }
                                    Rectangle {
                                        id: stepCard
                                        anchors.left: parent.left
                                        anchors.leftMargin: 62
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        height: 88
                                        radius: 16
                                        color: stepArea.containsMouse ? "#A02A3B70" : "#8C1A2A55"
                                        border.width: 1
                                        border.color: stepArea.containsMouse ? "#8016C8FF" : "#4D5A8DDA"

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 18
                                            anchors.rightMargin: 44
                                            anchors.topMargin: 12
                                            anchors.bottomMargin: 12
                                            spacing: 3
                                            Text { text: modelData[0]; color: primaryText; font.pixelSize: 15; font.bold: true }
                                            Text {
                                                text: modelData[1]
                                                color: secondaryText
                                                font.pixelSize: 12
                                                wrapMode: Text.WordWrap
                                                Layout.fillWidth: true
                                            }
                                        }
                                        Text {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 16
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: "›"
                                            color: stepArea.containsMouse ? "#16C8FF" : "#7886AD"
                                            font.pixelSize: 26
                                        }
                                        MouseArea {
                                            id: stepArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: window.currentPage = modelData[2]
                                        }
                                    }
                                }
                            }
                            Item { Layout.fillHeight: true }
                        }
                    }
                }
            }

            // ==============================================================
            // 1. Kalitlar
            // ==============================================================
            Item {
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 14

                    PageHead {
                        title: "Kalitlar"
                        subtitle: "Ikkita tub son va ochiq eksponentdan RSA kalit juftligini hosil qiling."
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 16

                        Card {
                            Layout.preferredWidth: 400
                            Layout.fillHeight: true
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 14

                                Text { text: "Parametrlar"; color: primaryText; font.pixelSize: 18; font.bold: true }
                                Field { id: pField; label: "Tub son p"; placeholder: "masalan, 61"; text: "61" }
                                Field { id: qField; label: "Tub son q"; placeholder: "masalan, 53"; text: "53" }
                                Field { id: eField; label: "Ochiq eksponent e"; placeholder: "masalan, 17"; text: "17" }
                                Text {
                                    text: "p va q har xil tub sonlar bo‘lsin. e esa φ(n) bilan o‘zaro tub bo‘lishi kerak. n = p·q qiymati 3 037 000 499 dan oshmasin."
                                    color: mutedText
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                                PrimaryBtn {
                                    text: "Kalitlarni yaratish"
                                    onClicked: window.resultText = rsa.generateKeys(pField.text, qField.text, eField.text)
                                }
                                GhostBtn {
                                    text: "Namuna qiymatlarni qo‘yish"
                                    onClicked: {
                                        pField.text = "61"
                                        qField.text = "53"
                                        eField.text = "17"
                                    }
                                }
                                Item { Layout.fillHeight: true }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 14

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12
                                Stat { title: "p"; value: rsa.pValue }
                                Stat { title: "q"; value: rsa.qValue }
                                Stat { title: "n = p · q"; value: rsa.nValue; accent: "#A45BFF" }
                                Stat { title: "φ(n)"; value: rsa.phiValue; accent: "#A45BFF" }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 14
                                KeyCard {
                                    title: "Ochiq kalit  (e, n)"
                                    value: rsa.keysReady ? "(" + rsa.eValue + ", " + rsa.nValue + ")" : "—"
                                    note: "Hamma bilan ulashiladi. Xabarni shifrlash va imzoni tekshirish uchun ishlatiladi."
                                    accent: "#16C8FF"
                                }
                                KeyCard {
                                    title: "Yopiq kalit  (d, n)"
                                    value: rsa.keysReady ? "(" + rsa.dValue + ", " + rsa.nValue + ")" : "—"
                                    note: "Faqat egasida qoladi. Deshifrlash va imzo yaratish uchun ishlatiladi."
                                    accent: "#A45BFF"
                                }
                            }

                            Card {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 20
                                    spacing: 10
                                    Text { text: "Hisob-kitob"; color: primaryText; font.pixelSize: 16; font.bold: true }
                                    Text {
                                        Layout.fillWidth: true
                                        color: "#D8E5FF"
                                        font.family: window.mono
                                        font.pixelSize: 14
                                        lineHeight: 1.5
                                        wrapMode: Text.WordWrap
                                        text: rsa.keysReady
                                            ? "n = p · q = " + rsa.pValue + " · " + rsa.qValue + " = " + rsa.nValue
                                            + "\nφ(n) = (p − 1)(q − 1) = " + rsa.phiValue
                                            + "\ne = " + rsa.eValue + ",  gcd(e, φ(n)) = 1"
                                            + "\nd = e⁻¹ mod φ(n) = " + rsa.dValue
                                            : "Kalitlar yaratilgach, hisob-kitob bosqichlari shu yerda ko‘rinadi."
                                    }
                                    Item { Layout.fillHeight: true }
                                }
                            }
                        }
                    }
                }
            }

            // ==============================================================
            // 2. Shifrlash
            // ==============================================================
            Item {
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 14

                    PageHead {
                        title: "Shifrlash"
                        subtitle: "Sonli xabar ochiq kalit (e, n) bilan shifrmatnga aylantiriladi."
                    }
                    Notice { visible: !rsa.keysReady; onGo: window.currentPage = 1 }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        Card {
                            Layout.preferredWidth: 440
                            Layout.preferredHeight: 300
                            Layout.alignment: Qt.AlignTop
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 14
                                RowLayout { Layout.fillWidth: true; Text { text: "Asl xabar"; color: primaryText; font.pixelSize: 18; font.bold: true; Layout.fillWidth: true } ModeSwitch {} }
                                Field { id: messageField; numeric: !window.textMode; label: window.textMode ? "Matn" : "Xabar M"; placeholder: window.textMode ? "Matn kiriting" : "Sonli xabarni kiriting"; text: "65" }
                                Text {
                                    text: window.textMode ? "Matn UTF-8 baytlarga ajratiladi, har bir bayt alohida shifrlanadi. Buning uchun n > 255 bo‘lishi kerak." : (rsa.keysReady ? "M qiymati 0 dan " + (Number(rsa.nValue) - 1) + " gacha bo‘lishi kerak." : ""); wrapMode: Text.WordWrap; Layout.fillWidth: true
                                    color: mutedText
                                    font.pixelSize: 12
                                }
                                Item { Layout.fillHeight: true }
                                PrimaryBtn {
                                    text: "Xabarni shifrlash"
                                    enabled: rsa.keysReady
                                    onClicked: {
                                        var r = window.textMode ? rsa.encryptText(messageField.text) : rsa.encryptMessage(messageField.text)
                                        window.resultText = r
                                        window.encResult = window.textMode ? window.extract(r, /Shifrlangan matn: ([0-9 ]+)/) : window.extract(r, /Shifrlangan xabar: (\d+)/)
                                    }
                                }
                            }
                        }

                        Card {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 300
                            Layout.alignment: Qt.AlignTop
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 10
                                Text { text: "Natija"; color: primaryText; font.pixelSize: 18; font.bold: true }
                                Text {
                                    text: window.textMode ? "Har bir bayt b uchun: c = bᵉ mod n" : rsa.keysReady ? "C = " + messageField.text + "^" + rsa.eValue + " mod " + rsa.nValue
                                        : "C = Mᵉ mod n"
                                    color: secondaryText
                                    font.pixelSize: 14
                                    font.family: window.mono
                                }
                                Item { Layout.fillHeight: true }
                                Text { text: window.textMode ? "Shifrlangan baytlar (probel bilan ajratilgan)" : "Shifrmatn C"; color: mutedText; font.pixelSize: 12 }
                                Text {
                                    text: window.encResult !== "" ? window.encResult : "—"
                                    wrapMode: Text.WrapAnywhere
                                    maximumLineCount: window.textMode ? 6 : 1
                                    color: cyan
                                    font.pixelSize: window.textMode ? 16 : 44
                                    font.bold: true
                                    font.family: window.mono
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                                GhostBtn {
                                    visible: window.encResult !== ""
                                    text: "Deshifrlashga yuborish"
                                    onClicked: {
                                        cipherField.text = window.encResult
                                        window.currentPage = 3
                                    }
                                }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }
            }

            // ==============================================================
            // 3. Deshifrlash
            // ==============================================================
            Item {
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 14

                    PageHead {
                        title: "Deshifrlash"
                        subtitle: "Shifrmatn yopiq kalit d yordamida asl xabarga qaytariladi."
                    }
                    Notice { visible: !rsa.keysReady; onGo: window.currentPage = 1 }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        Card {
                            Layout.preferredWidth: 440
                            Layout.preferredHeight: 300
                            Layout.alignment: Qt.AlignTop
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 14
                                RowLayout { Layout.fillWidth: true; Text { text: "Shifrlangan xabar"; color: primaryText; font.pixelSize: 18; font.bold: true; Layout.fillWidth: true } ModeSwitch {} }
                                Field { id: cipherField; numeric: !window.textMode; label: window.textMode ? "Shifrlangan baytlar" : "Shifrmatn C"; placeholder: window.textMode ? "Sonlarni probel bilan kiriting" : "Shifrlangan sonni kiriting"; text: "2790" }
                                Text {
                                    text: window.textMode ? "Shifrlash bo‘limida chiqqan sonlar ketma-ketligini probel bilan kiriting." : (rsa.keysReady ? "C qiymati 0 dan " + (Number(rsa.nValue) - 1) + " gacha bo‘lishi kerak." : ""); wrapMode: Text.WordWrap; Layout.fillWidth: true
                                    color: mutedText
                                    font.pixelSize: 12
                                }
                                Item { Layout.fillHeight: true }
                                PrimaryBtn {
                                    text: "Xabarni shifrlash"
                                    enabled: rsa.keysReady
                                    onClicked: {
                                        var r = window.textMode ? rsa.decryptText(cipherField.text) : rsa.decryptMessage(cipherField.text)
                                        window.resultText = r
                                        window.decResult = window.textMode ? window.extract(r, /Deshifrlangan matn: ([\s\S]*)/) : window.extract(r, /Deshifrlangan xabar: (\d+)/)
                                    }
                                }
                            }
                        }

                        Card {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 300
                            Layout.alignment: Qt.AlignTop
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 10
                                Text { text: "Natija"; color: primaryText; font.pixelSize: 18; font.bold: true }
                                Text {
                                    text: window.textMode ? "Har bir bayt uchun: b = cᵈ mod n" : rsa.keysReady ? "M = " + cipherField.text + "^" + rsa.dValue + " mod " + rsa.nValue
                                        : "M = Cᵈ mod n"
                                    color: secondaryText
                                    font.pixelSize: 14
                                    font.family: window.mono
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                                Item { Layout.fillHeight: true }
                                Text { text: window.textMode ? "Asl matn" : "Asl xabar M"; color: mutedText; font.pixelSize: 12 }
                                Text {
                                    text: window.decResult !== "" ? window.decResult : "—"
                                    wrapMode: Text.Wrap
                                    maximumLineCount: window.textMode ? 4 : 1
                                    color: purple
                                    font.pixelSize: window.textMode ? 28 : 44
                                    font.bold: true
                                    font.family: window.mono
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }
            }

            // ==============================================================
            // 4. Elektron imzo
            // ==============================================================
            Item {
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 14

                    PageHead {
                        title: "Elektron imzo"
                        subtitle: "Yopiq kalit bilan imzolang, ochiq kalit bilan imzoning haqiqiyligini tekshiring."
                    }
                    Notice { visible: !rsa.keysReady; onGo: window.currentPage = 1 }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16

                        Card {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 380
                            Layout.alignment: Qt.AlignTop
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 14
                                Text { text: "Imzo yaratish"; color: primaryText; font.pixelSize: 18; font.bold: true }
                                Field { id: signMsgField; label: "Imzolanadigan xabar"; placeholder: "Xabarni kiriting"; text: "65" }
                                PrimaryBtn {
                                    text: "Imzo yaratish"
                                    enabled: rsa.keysReady
                                    onClicked: {
                                        var r = rsa.signMessage(signMsgField.text)
                                        window.resultText = r
                                        var s = window.extract(r, /Elektron imzo: (\d+)/)
                                        if (s !== "") {
                                            window.signResult = s
                                            sigField.text = s
                                            verMsgField.text = signMsgField.text
                                            window.verifyState = 0
                                        }
                                    }
                                }
                                Item { Layout.fillHeight: true }
                                Text { text: "Elektron imzo S = Mᵈ mod n"; color: mutedText; font.pixelSize: 12 }
                                Text {
                                    text: window.signResult !== "" ? window.signResult : "—"
                                    color: cyan
                                    font.pixelSize: 40
                                    font.bold: true
                                    font.family: window.mono
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Card {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 380
                            Layout.alignment: Qt.AlignTop
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 22
                                spacing: 14
                                Text { text: "Imzoni tekshirish"; color: primaryText; font.pixelSize: 18; font.bold: true }
                                Field { id: verMsgField; label: "Asl xabar"; placeholder: "Asl xabar"; text: "65" }
                                Field { id: sigField; label: "Elektron imzo"; placeholder: "Imzo qiymatini kiriting" }
                                PrimaryBtn {
                                    text: "Imzoni tekshirish"
                                    enabled: rsa.keysReady
                                    onClicked: {
                                        var r = rsa.verifySignature(verMsgField.text, sigField.text)
                                        window.resultText = r
                                        window.verifyState = r.indexOf("SIGNATURE VERIFIED") === 0 ? 1
                                            : (r.indexOf("SIGNATURE INVALID") === 0 ? 2 : 0)
                                    }
                                }
                                Item { Layout.fillHeight: true }
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 46
                                    radius: 12
                                    visible: window.verifyState !== 0
                                    color: window.verifyState === 1 ? "#2216C880" : "#22FF4D6D"
                                    border.width: 1
                                    border.color: window.verifyState === 1 ? "#7016C880" : "#70FF4D6D"
                                    Text {
                                        anchors.centerIn: parent
                                        text: window.verifyState === 1 ? "✓  Imzo haqiqiy" : "✕  Imzo haqiqiy emas"
                                        color: window.verifyState === 1 ? "#B8F5DC" : "#FFC2CC"
                                        font.pixelSize: 15
                                        font.bold: true
                                    }
                                }
                            }
                        }
                    }
                    Item { Layout.fillHeight: true }
                }
            }
        }

        // ---- Konsol ----
        Card {
            Layout.fillWidth: true
            Layout.preferredHeight: 118
            radius: 16
            color: "#C0070D20"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Rectangle { width: 9; height: 9; radius: 5; color: "#FF5F6D" }
                    Rectangle { width: 9; height: 9; radius: 5; color: "#FFC857" }
                    Rectangle { width: 9; height: 9; radius: 5; color: "#27E39A" }
                    Text { text: "Amal natijasi"; color: secondaryText; font.pixelSize: 12; Layout.leftMargin: 6 }
                    Item { Layout.fillWidth: true }
                    Button {
                        id: clearBtn
                        text: "Tozalash"
                        implicitHeight: 24
                        onClicked: window.resultText = "Natija oynasi tozalandi."
                        background: Rectangle {
                            radius: 8
                            color: clearBtn.hovered ? "#66263C70" : "#44263C70"
                            border.color: "#4D638FB8"
                        }
                        contentItem: Text {
                            text: clearBtn.text
                            color: "#C5D2F1"
                            font.pixelSize: 11
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    TextArea {
                        readOnly: true
                        selectByMouse: true
                        text: window.resultText
                        color: "#D5E1FA"
                        font.family: window.mono
                        font.pixelSize: 12
                        wrapMode: TextArea.Wrap
                        background: null
                        padding: 4
                    }
                }
            }
        }
    }
}
