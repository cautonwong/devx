// qt/01-counter-app/main.qml
import QtQuick 2.15
import QtQuick.Controls 2.15

ApplicationWindow {
    visible: true
    width: 400
    height: 300
    title: "Qt Counter App"

    property int counter: 0

    Column {
        anchors.centerIn: parent
        spacing: 20

        Text {
            id: counterText
            text: "Counter: " + parent.parent.counter
            font.pixelSize: 24
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Row {
            spacing: 10
            anchors.horizontalCenter: parent.horizontalCenter

            Button {
                text: "Increment"
                onClicked: parent.parent.counter++
            }

            Button {
                text: "Decrement"
                onClicked: parent.parent.counter--
            }
        }
    }
}
