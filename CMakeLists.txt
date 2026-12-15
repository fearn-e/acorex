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
#   cmake -S . -B build (? -G Ninja)
#   cmake --build build (? --parallel 2)

# WINDOWS BUILD
#   cmake -S . -B build -G "Visual Studio 17 2022" -A x64;
#   cmake --build build --config Release

# EXTRA ACOREX CMAKE OPTIONS
#   -DACOREX_DEPS_FOLDER "" - set where all deps like OF, FluCoMa, etc, are located/downloaded to, defaults to acorex/deps
#   -DACOREX_CLEAN_DEPS ON - force re-download of deps, completely clears deps folder

cmake_minimum_required(VERSION 3.22)

# set to MultiThreadedDLL (MD) to align with OF, overriding FluCoMa's MT setting
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")

# default to release builds
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif()

# app/project name
set(ACOREX_NAME "ACorEx")
project(${ACOREX_NAME} LANGUAGES C CXX)

# deps folder for less re-downloading when clearing build/
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/acorex_dependencies.cmake")
if(ACOREX_DEPS_ERROR)
  message("cancelling cmake run...")
  return()
endif()

include("${OF_ROOT}/libs/openFrameworksCompiled/project/CMake/openFrameworks.cmake")

# SOURCE files and ADDONS, configuring the app itself and OF
of_add_app(${ACOREX_NAME} ADDONS ofxAudioFile ofxDropdown ofxGui ofxMidi ofxOsc)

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