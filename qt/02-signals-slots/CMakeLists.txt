# qt/02-signals-slots/CMakeLists.txt
cmake_minimum_required(VERSION 3.5)

project(signals-slots LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt5 COMPONENTS Core Qml Quick REQUIRED)

add_executable(signals-slots
  main.cpp
  backend.cpp
  backend.h
  main.qml
)

target_link_libraries(signals-slots
  Qt5::Core
  Qt5::Qml
  Qt5::Quick
)
