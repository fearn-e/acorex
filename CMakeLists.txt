# The MIT License (MIT)
#
# Copyright (c) 2026-2026 Elowyn Fearne
#
# Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"),
# to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense,
# and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
# WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

# LINUX BUILD
#   cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
#   cmake --build build --parallel ?(2?)

# WINDOWS BUILD
#   cmake -S . -B build -G "Visual Studio 17 2022" -A x64;
#   cmake --build build --config Release

# TODO - try OF_PRECOMPILED_HEADER=ON precompiles ofMain.h for the app's src/ C++ files.
#         for this, add a message() to if(OF_PRECOMPILED)HEADER)
#         to show which source files it's including
#         and find if it's skipping stuff in src/Analyser and etc sub-folders
# TODO - setup automatic deps folders properly

cmake_minimum_required(VERSION 3.22)

# set to MultiThreadedDLL (MD) to align with OF, overriding FluCoMa's MT setting
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")

if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif()

# TODO - AUTOMATE DEPS STUFF
# make deps/ directory
# add option to force clearing and re-downloading deps/
# FetchContent OpenFrameworks

set(ACOREX_DEPS_FOLDER "${CMAKE_CURRENT_SOURCE_DIR}/deps")

if(NOT ACOREX_FORCE_DOWNLOAD_DEPS)
  set(ACOREX_FORCE_DOWNLOAD_DEPS OFF)
endif()

if(NOT EXISTS "${ACOREX_DEPS_FOLDER}")
  message(WARNING "ACOREX_DEBUG - Dependencies folder does not exist, forcing downloads.")
  set(ACOREX_FORCE_DOWNLOAD_DEPS ON)
elseif(EXISTS "${ACOREX_DEPS_FOLDER}" AND ACOREX_FORCE_DOWNLOAD_DEPS)
  message(WARNING "ACOREX_DEBUG - Downloads forced, deleting existing deps folder.")
  file(REMOVE_RECURSE "${ACOREX_DEPS_FOLDER}")
endif()

if()
  file(MAKE_DIRECTORY "${ACOREX_DEPS_FOLDER}")
endif()

include(FetchContent)

function(check_dependency_download FORCE NAME PATH URL BRANCH)
  if(FORCE OR NOT EXISTS ${PATH})
    message(WARNING "ACOREX_DEBUG - Fetching dependency ${URL} on branch ${BRANCH}")
    #execute_process(COMMAND "git clone -v --depth 1 -b ${BRANCH} ${URL} ${PATH}")
    FetchContent_Populate(
      ${NAME}
      GIT_REPOSITORY  ${URL}
      GIT_TAG         ${BRANCH}
      GIT_SHALLOW     TRUE
      GIT_PROGRESS    TRUE
      SOURCE_DIR      "${PATH}"
    )
  endif()
endfunction()

check_dependency_download(${ACOREX_FORCE_DOWNLOAD_DEPS} FluCoMa "${ACOREX_DEPS_FOLDER}/flucoma-core" "https://github.com/fearn-e/flucoma-core" "acorex" )
check_dependency_download(${ACOREX_FORCE_DOWNLOAD_DEPS} openframeworks "${ACOREX_DEPS_FOLDER}/openframeworks" "https://github.com/fearn-e/openframeworks" "acorex" )
set(OF_ROOT "${ACOREX_DEPS_FOLDER}/openframeworks" CACHE PATH "")
#execute_process(COMMAND "${OF_ROOT}/scripts/dev/download_libs.sh")

check_dependency_download(${ACOREX_FORCE_DOWNLOAD_DEPS} ofxDropdown "${OF_ROOT}/addons/ofxDropdown" "https://github.com/fearn-e/ofxDropdown" "master" )
check_dependency_download(${ACOREX_FORCE_DOWNLOAD_DEPS} ofxAudioFile "${OF_ROOT}/addons/ofxAudioFile" "https://github.com/fearn-e/ofxAudioFile" "master" )
check_dependency_download(${ACOREX_FORCE_DOWNLOAD_DEPS} ofxMidi "${OF_ROOT}/addons/ofxMidi" "https://github.com/fearn-e/ofxMidi" "master" )

message(WARNING "ACOREX_DEBUG - DEBUG FINISHED 2")
return()

# dependency paths
#file(DOWNLOAD https://github.com/fearn-e/openframeworks/archive/refs/heads/acorex.zip "${ACOREX_DEPS_FOLDER}/zip-openframeworks" SHOW_PROGRESS)
#file(ARCHIVE_EXTRACT INPUT "${ACOREX_DEPS_FOLDER}/zip-openframeworks" DESTINATION "${ACOREX_DEPS_FOLDER}/" VERBOSE)
set(FLUID_PATH "${ACOREX_DEPS_FOLDER}/flucoma-core" CACHE PATH "")
# set(HISS_PATH "${ACOREX_DEPS_FOLDER}/hisstools_library" CACHE PATH "")
# set(EIGEN_PATH "${ACOREX_DEPS_FOLDER}/eigen" CACHE PATH "")
# set(SPECTRA_PATH "${ACOREX_DEPS_FOLDER}/spectra" CACHE PATH "")
# # set(JSON_PATH "${ACOREX_DEPS_FOLDER}/json" CACHE PATH "")
# set(MEMORY_PATH "${ACOREX_DEPS_FOLDER}/memory" CACHE PATH "")
# set(FMT_PATH "${ACOREX_DEPS_FOLDER}/fmt" CACHE PATH "")

# app/project name
set(ACOREX_NAME "ACorEx")
project(${ACOREX_NAME} LANGUAGES C CXX)

include("${OF_ROOT}/libs/openFrameworksCompiled/project/CMake/openFrameworks.cmake")

# MAC ONLY I THINK
# app version and build number (macOS / iOS / tvOS Info.plist), like APP_VERSION /
# APP_BUILD in a config.make; the version defaults to project(... VERSION), then 1.0
# set(APP_VERSION 1.0)
# set(APP_BUILD 1)

# SOURCE files and ADDONS, configuring the app itself and OF
of_add_app(${ACOREX_NAME} ADDONS ofxAudioFile ofxDropdown ofxGui ofxMidi ofxOsc)

# TODO - replace of_add_app with manual steps?
#         or rather, edit the function in OFApp.cmake to better suit my needs
#         maybe even push it back upstream if the changes are good and clean

# TEMP file dialog crash fix until issue is resolved on OF repo
# set_property(TARGET openFrameworks_deps APPEND PROPERTY
#     INTERFACE_LINK_OPTIONS "LINKER:--exclude-libs,libpng16.a")

# compile with /bigobj on windows
if(MSVC)
    target_compile_options(${ACOREX_NAME} PRIVATE /bigobj)
endif()

# fetch and setup flucoma cmake stuff
include(FetchContent)
set(FETCHCONTENT_QUIET FALSE)
FetchContent_Declare(
  FluCoMa
  GIT_SHALLOW TRUE
  GIT_REPOSITORY https://github.com/fearn-e/flucoma-core
  GIT_PROGRESS TRUE
  GIT_TAG acorex
  EXCLUDE_FROM_ALL
)
if(FLUID_PATH)
  get_filename_component(
    FETCHCONTENT_SOURCE_DIR_FLUCOMA ${FLUID_PATH} ABSOLUTE
  )
endif()
FetchContent_MakeAvailable(FluCoMa)

# link acorex to flucoma
target_link_libraries(${ACOREX_NAME} PRIVATE FLUID_DECOMPOSITION)
target_compile_options(${ACOREX_NAME} PRIVATE ${FLUID_ARCH})

# DEBUG MESSAGES
#message(STATUS "ACOREX:FluCoMa populated  : ${flucoma_POPULATED}")
#message(STATUS "ACOREX:FluCoMa source dir : ${flucoma_SOURCE_DIR}")
#message(STATUS "ACOREX:FluCoMa binary dir : ${flucoma_BINARY_DIR}")
#message(STATUS "ACOREX:MSVC Runtime       : ${CMAKE_MSVC_RUNTIME_LIBRARY}")