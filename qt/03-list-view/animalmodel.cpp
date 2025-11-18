// qt/03-list-view/animalmodel.cpp
#include "animalmodel.h"

AnimalModel::AnimalModel(QObject *parent)
    : QAbstractListModel(parent)
{
    m_animals.append({ "Dog", "Medium" });
    m_animals.append({ "Cat", "Small" });
    m_animals.append({ "Bird", "Small" });
    m_animals.append({ "Fish", "Small" });
    m_animals.append({ "Elephant", "Large" });
    m_animals.append({ "Lion", "Large" });
}

int AnimalModel::rowCount(const QModelIndex &parent) const
{
    if (parent.isValid())
        return 0;
    return m_animals.count();
}

QVariant AnimalModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid())
        return QVariant();

    const Animal &animal = m_animals.at(index.row());
    switch (role) {
    case TypeRole:
        return animal.type;
    case SizeRole:
        return animal.size;
    default:
        return QVariant();
    }
}

QHash<int, QByteArray> AnimalModel::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles[TypeRole] = "type";
    roles[SizeRole] = "size";
    return roles;
}
