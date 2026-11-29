cmake_minimum_required(VERSION 3.20)

project(YuriAcrylic LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick Qml Widgets)
find_package(KF6WindowSystem REQUIRED)

add_library(yuriacrylic MODULE plugin.cpp)

target_link_libraries(yuriacrylic PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::Qml
    Qt6::Widgets
    KF6::WindowSystem
)
