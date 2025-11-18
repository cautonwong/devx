# qt/03-list-view/CMakeLists.txt
cmake_minimum_required(VERSION 3.5)

project(list-view LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt5 COMPONENTS Core Qml Quick REQUIRED)

add_executable(list-view
  main.cpp
  animalmodel.cpp
  animalmodel.h
  main.qml
)

target_link_libraries(list-view
  Qt5::Core
  Qt5::Qml
  Qt5::Quick
)
