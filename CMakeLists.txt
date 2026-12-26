cmake_minimum_required(VERSION 3.16)

project(Cloud VERSION 0.1 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickShapes Network LinguistTools)

qt_standard_project_setup(
    REQUIRES 6.10
    I18N_SOURCE_LANGUAGE en
    I18N_TRANSLATED_LANGUAGES ko
)

add_subdirectory(shared-ui)

include("core/sources.cmake")

# 윈도우랑 맥에서 각자 네트워크 프루비더를 제외한 나머지를 각 플랫폼의 프루비더로 대체함
if(WIN32)
    list(REMOVE_ITEM CLOUD_SOURCES
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_platform_utils.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_platform_utils.h"
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_secure_storage_provider.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_secure_storage_provider.h"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_platform_utils_shared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_platform_utils_shared.h"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_secure_storage_provider_shared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_secure_storage_provider_shared.h"
    )
    list(APPEND CLOUD_SOURCES
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/src/Win32PlatformUtils.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/src/Win32PlatformUtils.h"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/src/Win32SecureStorageProvider.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/src/Win32SecureStorageProvider.h"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/SharedCoreWindows/src/Win32PlatformUtilsShared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/SharedCoreWindows/src/Win32PlatformUtilsShared.h"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/SharedCoreWindows/src/Win32SecureStorageProviderShared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-windows/SharedCoreWindows/src/Win32SecureStorageProviderShared.h"
    )
    list(APPEND CLOUD_INCLUDE_DIRS
            ${CMAKE_CURRENT_LIST_DIR}/core-windows/src
            ${CMAKE_CURRENT_LIST_DIR}/core-windows/SharedCoreWindows/src
    )
elseif(APPLE)
    list(REMOVE_ITEM CLOUD_SOURCES
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_platform_utils.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_platform_utils.h"
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_secure_storage_provider.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/src/linux_secure_storage_provider.h"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_platform_utils_shared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_platform_utils_shared.h"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_secure_storage_provider_shared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core/shared-core-linux/src/linux_secure_storage_provider_shared.h"
    )
    list(APPEND CLOUD_SOURCES
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/src/macos_platform_utils.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/src/macos_platform_utils.h"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/src/macos_secure_storage_provider.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/src/macos_secure_storage_provider.h"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/shared-core-macos/src/macos_platform_utils_shared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/shared-core-macos/src/macos_platform_utils_shared.h"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/shared-core-macos/src/macos_secure_storage_provider_shared.cpp"
            "${CMAKE_CURRENT_LIST_DIR}/core-macos/shared-core-macos/src/macos_secure_storage_provider_shared.h"
    )
    list(APPEND CLOUD_INCLUDE_DIRS
            ${CMAKE_CURRENT_LIST_DIR}/core-macos/src
            ${CMAKE_CURRENT_LIST_DIR}/core-macos/shared-core-macos/src
    )
endif()

#    리눅스 코어에서는 shared-core 의 변수를 비롯한 소스와 인클루드 디렉토리가 전부 CLOUD_SOURCES 와 CLOUD_INCLUDE_DIRS 에 합쳐져있음
#    Qt 전용 소스와 인클루드 디렉토리는 CLOUD_QT_SOURCES 와 CLOUD_QT_INCLUDE_DIRS 에 합쳐져있음
qt_add_executable(appCloud
        src/main.cpp
        ${CLOUD_SOURCES}
        ${CLOUD_QT_SOURCES}
        ${CLOUD_QML_BINDING_SOURCES}
)

target_include_directories(appCloud PRIVATE
        ${CMAKE_CURRENT_LIST_DIR}/src
        ${CLOUD_INCLUDE_DIRS}
        ${CLOUD_QT_INCLUDE_DIRS}
        ${CLOUD_QML_BINDING_INCLUDE_DIRS}
)

set_source_files_properties(qml/Icons.qml PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(appCloud
        URI Cloud
        SOURCES

        QML_FILES
        qml/Main.qml
        qml/MainPage.qml
        qml/LoginPage.qml
        qml/RegisterPage.qml
        qml/SettingsWindow.qml
        qml/Icons.qml
        qml/ItemsViewTab.qml
        qml/SidebarPlace.qml

        RESOURCES
        fonts/Icons.ttf

        DEPENDENCIES
        TARGET shared_ui
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appCloud PROPERTIES
        #    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appCloud
        MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
        MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
        MACOSX_BUNDLE TRUE
        WIN32_EXECUTABLE TRUE
)

# core/sources.cmake 에 있음
find_cloud_qt_dependencies()

target_link_libraries(appCloud
        PRIVATE Qt6::Quick Qt6::QuickShapes Qt6::Network shared_ui ${CLOUD_QT_DEPS}
)

# QQmlApplicationEngine은 메인 QML 모듈 옆 i18n/ 에서 qml_<로케일>.qm 만 읽는다.
# 카탈로그 이름은 qml 이어야 하고, 리소스 경로는 /qt/qml/<URI>/i18n 이다.
# 문자열을 고친 뒤에는 cmake --build <build> --target update_translations 로 .ts 를 갱신한다.
qt_add_translations(appCloud
        SOURCE_TARGETS appCloud shared_ui
        TS_FILE_BASE qml
        TS_FILE_DIR i18n
        RESOURCE_PREFIX "/qt/qml/Cloud/i18n"
)

if(APPLE)
    target_link_libraries(appCloud PRIVATE
            "-framework AppKit"
            "-framework CoreFoundation"
            "-framework Security"
            "-framework SystemConfiguration"
            "-framework UniformTypeIdentifiers"
    )
endif ()

install(TARGETS appCloud
        BUNDLE DESTINATION Cloud
        LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
