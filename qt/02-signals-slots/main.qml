// qt/02-signals-slots/main.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import io.devx.backend 1.0

ApplicationWindow {
    visible: true
    width: 400
    height: 300
    title: "Qt Signals & Slots"

    Backend {
        id: cppBackend
        onUserNameChanged: {
            console.log("C++ userName property changed to: " + userName)
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 20

        Text {
            text: "Name from C++: " + cppBackend.userName
            font.pixelSize: 20
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Button {
            text: "Send Signal to C++"
            anchors.horizontalCenter: parent.horizontalCenter
            onClicked: {
                cppBackend.onQmlButtonClicked("Hello from QML!")
            }
        }
    }
}
