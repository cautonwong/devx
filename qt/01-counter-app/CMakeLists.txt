# qt/01-counter-app/CMakeLists.txt
cmake_minimum_required(VERSION 3.5)

project(counter-app LANGUAGES CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt5 COMPONENTS Core Qml Quick REQUIRED)

add_executable(counter-app
  main.cpp
  main.qml
)

target_link_libraries(counter-app
  Qt5::Core
  Qt5::Qml
  Qt5::Quick
)
