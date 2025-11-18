// qt/02-signals-slots/backend.cpp
#include "backend.h"
#include <QDebug>

Backend::Backend(QObject *parent) : QObject(parent)
{
    m_userName = "C++ Backend";
}

QString Backend::userName()
{
    return m_userName;
}

void Backend::setUserName(const QString &userName)
{
    if (m_userName == userName)
        return;

    m_userName = userName;
    emit userNameChanged();
}

void Backend::onQmlButtonClicked(const QString &text)
{
    qDebug() << "QML button clicked with text:" << text;
    setUserName("User from QML");
}
