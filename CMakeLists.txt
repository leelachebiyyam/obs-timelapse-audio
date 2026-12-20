cmake_minimum_required(VERSION 3.28...3.30)

include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/common/bootstrap.cmake" NO_POLICY_SCOPE)

project(${_name} VERSION ${_version})

option(ENABLE_FRONTEND_API "Use obs-frontend-api for UI functionality" ON)
option(ENABLE_QT "Use Qt functionality" ON)

if(NOT ENABLE_FRONTEND_API OR NOT ENABLE_QT)
  message(FATAL_ERROR "OBS Timelapse requires obs-frontend-api and Qt 6.")
endif()

include(compilerconfig)
include(defaults)
include(helpers)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_library(${CMAKE_PROJECT_NAME} MODULE)

find_package(libobs REQUIRED)
target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE OBS::libobs)

find_package(FFmpeg REQUIRED COMPONENTS avcodec avfilter avformat avutil swresample swscale)
target_link_libraries(
  ${CMAKE_PROJECT_NAME}
  PRIVATE FFmpeg::avcodec
          FFmpeg::avfilter
          FFmpeg::avformat
          FFmpeg::avutil
          FFmpeg::swresample
          FFmpeg::swscale
)

find_package(obs-frontend-api REQUIRED)
target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE OBS::obs-frontend-api)

find_package(Qt6 REQUIRED COMPONENTS Widgets Core)
target_link_libraries(${CMAKE_PROJECT_NAME} PRIVATE Qt6::Core Qt6::Widgets)
target_compile_options(
  ${CMAKE_PROJECT_NAME}
  PRIVATE $<$<C_COMPILER_ID:Clang,AppleClang>:-Wno-quoted-include-in-framework-header -Wno-comma>
)

target_sources(
  ${CMAKE_PROJECT_NAME}
  PRIVATE src/audio-muxer.cpp
          src/audio-recorder.cpp
          src/capture-session.cpp
          src/controls-button.cpp
          src/controller.cpp
          src/core-utils.cpp
          src/mkv-writer.cpp
          src/png-writer.cpp
          src/plugin-main.cpp
          src/settings.cpp
          src/timelapse-dialog.cpp
)

include(CTest)
if(BUILD_TESTING)
  add_executable(
    obs-timelapse-core-tests
    tests/test-core-utils.cpp
    src/audio-muxer.cpp
    src/core-utils.cpp
    src/mkv-writer.cpp
    src/png-writer.cpp
    src/settings.cpp
  )
  target_include_directories(obs-timelapse-core-tests PRIVATE src)
  target_link_libraries(
    obs-timelapse-core-tests
    PRIVATE OBS::libobs
            OBS::obs-frontend-api
            Qt6::Core
            Qt6::Gui
            FFmpeg::avcodec
            FFmpeg::avfilter
            FFmpeg::avformat
            FFmpeg::avutil
            FFmpeg::swresample
            FFmpeg::swscale
  )
  if(APPLE)
    # Tests run outside OBS.app, so they need the SDK's framework paths.
    set(_test_runpaths "${CMAKE_CURRENT_SOURCE_DIR}/.deps/Frameworks")
    foreach(_prefix IN LISTS CMAKE_PREFIX_PATH)
      list(APPEND _test_runpaths "${_prefix}/lib" "${_prefix}/Frameworks")
    endforeach()
    list(JOIN _test_runpaths " " _test_runpaths)
    set_target_properties(
      obs-timelapse-core-tests
      PROPERTIES XCODE_ATTRIBUTE_LD_RUNPATH_SEARCH_PATHS "${_test_runpaths}"
                 XCODE_ATTRIBUTE_ENABLE_HARDENED_RUNTIME NO
                 XCODE_ATTRIBUTE_ENABLE_HARDENED_RUNTIME[variant=RelWithDebInfo] NO
    )
  endif()
  add_test(NAME obs-timelapse-core-tests COMMAND obs-timelapse-core-tests)
endif()

set_target_properties_plugin(${CMAKE_PROJECT_NAME} PROPERTIES OUTPUT_NAME ${_name})
