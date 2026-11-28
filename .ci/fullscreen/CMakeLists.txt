# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.22)
project(MirrorFullscreenProbe LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
find_package(Qt6 6.12 REQUIRED COMPONENTS Quick Test)

set(NECTARLINK_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../.." CACHE PATH "NectarLink checkout")
set(qml "${NECTARLINK_SOURCE_DIR}/desktop/app/qml")
set(imports "${CMAKE_CURRENT_BINARY_DIR}/imports")
set(module "${imports}/app/nectarlink")
file(MAKE_DIRECTORY "${module}")

function(stage_qml directory)
    foreach(filename IN LISTS ARGN)
        configure_file("${directory}/${filename}" "${module}/${filename}" COPYONLY)
    endforeach()
endfunction()

stage_qml("${CMAKE_CURRENT_SOURCE_DIR}/stubs" qmldir AppController.qml MediaList.qml Mirror.qml Preferences.qml VideoView.qml)
stage_qml("${qml}" MirrorWindow.qml Theme.qml Tokens.qml Icons.qml)
stage_qml("${qml}/components" Button.qml Icon.qml IconButton.qml RoundedImage.qml Spinner.qml Txt.qml WindowPlacement.qml)
file(SHA256 "${qml}/MirrorWindow.qml" mirror_sha)
message(STATUS "MirrorWindow.qml SHA256: ${mirror_sha}")

add_executable(mirror-fullscreen-probe probe.cpp)
target_link_libraries(mirror-fullscreen-probe PRIVATE Qt6::Quick Qt6::Test)
enable_testing()
if(WIN32)
    set(expected_qpa windows)
elseif(APPLE)
    set(expected_qpa cocoa)
else()
    set(expected_qpa xcb)
endif()
add_test(NAME mirror-fullscreen-native
    COMMAND mirror-fullscreen-probe "${imports}" "${module}/MirrorWindow.qml" ${expected_qpa})
set_tests_properties(mirror-fullscreen-native PROPERTIES
    TIMEOUT 65
    ENVIRONMENT "QT_QPA_PLATFORM=${expected_qpa};QT_QUICK_BACKEND=software")
