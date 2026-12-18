
cmake_minimum_required(VERSION 3.21)

project(RSA_Security VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.12 REQUIRED COMPONENTS Quick)

qt_standard_project_setup()

qt_add_executable(RSA_Security
        main.cpp
        RsaCore.h
        RsaController.h
)

qt_add_qml_module(RSA_Security
        URI RSASecurity
        VERSION 1.0
        QML_FILES
        Main.qml
)

target_link_libraries(RSA_Security
        PRIVATE Qt6::Quick
)
