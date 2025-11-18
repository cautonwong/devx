// qt/03-list-view/main.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import io.devx.models 1.0

ApplicationWindow {
    visible: true
    width: 400
    height: 400
    title: "Qt ListView with C++ Model"

    AnimalModel {
        id: animalModel
    }

    ListView {
        anchors.fill: parent
        model: animalModel
        delegate: Item {
            width: parent.width
            height: 40
            
            Row {
                spacing: 10
                anchors.verticalCenter: parent.verticalCenter
                
                Text {
                    text: "Type: " + type
                    font.bold: true
                }
                Text {
                    text: "(Size: " + size + ")"
                }
            }
        }
    }
}
