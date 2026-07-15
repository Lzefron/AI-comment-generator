cmake_minimum_required(VERSION 3.16)
project(FacebookAI VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick Network Core Gui)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appFacebookAI
    main.cpp
    networkmanager.h
    networkmanager.cpp
)

qt_add_qml_module(appFacebookAI
    URI FacebookAI
    VERSION 1.0
    QML_FILES
        Main.qml
)

set_target_properties(appFacebookAI PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appFacebookAI
    PRIVATE
        Qt6::Quick
        Qt6::Network
        Qt6::Core
        Qt6::Gui
)

include(GNUInstallDirs)
install(TARGETS appFacebookAI
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
