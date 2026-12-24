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

# BUILD
#   cmake --preset {linux|windows}-{debug|release|stable}
#   cmake --build build --preset {linux|windows}-{debug|release|stable}

# EXTRA ACOREX CMAKE OPTIONS
option(BUILD_STABLE "Build Stable variant of the Release build type" OFF)
option(ACOREX_CLEAN_DEPS "Force re-download all dependencies, completely clears deps folder" OFF)
option(ACOREX_DOWNLOAD_OF_LIBS "Force invoking OF script download_libs.sh, for when OF repo was manually downloaded" OFF)
set(ACOREX_DEPS_FOLDER "${CMAKE_CURRENT_SOURCE_DIR}/deps" CACHE PATH "Set where all dependencies (OF, FluCoMa, etc) are downloaded to, defaults to acorex/deps")

cmake_minimum_required(VERSION 3.22)

# set to MultiThreadedDLL (MD) to align with OF, overriding FluCoMa's MT setting
set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")

# default to release builds
if(NOT CMAKE_BUILD_TYPE OR BUILD_STABLE)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif()

# app/project name
set(ACOREX_NAME "ACorEx")
project(${ACOREX_NAME} LANGUAGES C CXX)

# setup version
set(ACorEx_VERSION_MAJOR  2  )
set(ACorEx_VERSION_MINOR  0  )
set(ACorEx_VERSION_PATCH  0  )

include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/acorex_versioning.cmake")

# setup dependencies
include("${CMAKE_CURRENT_SOURCE_DIR}/cmake/acorex_dependencies.cmake")

# include openframeworks
include("${OF_ROOT}/libs/openFrameworksCompiled/project/CMake/openFrameworks.cmake")

# main app target + openframeworks linking
of_add_app(${ACOREX_NAME} ADDONS ofxAudioFile ofxDropdown ofxGui ofxMidi ofxOsc)

# add stable configuration type
if(BUILD_STABLE)
    target_compile_definitions(${ACOREX_NAME} PRIVATE ACOREX_BUILD_CONFIG_STABLE)
else()
    target_compile_definitions(${ACOREX_NAME} PRIVATE
        $<$<CONFIG:Release>:ACOREX_BUILD_CONFIG_RELEASE>
        $<$<CONFIG:Debug>:ACOREX_BUILD_CONFIG_DEBUG>
    )
endif()

# include build directory for version config file
target_include_directories(${ACOREX_NAME} PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/versioning")

# compile with /bigobj on windows
if(MSVC)
    target_compile_options(${ACOREX_NAME} PRIVATE /bigobj)
endif()

# include flucoma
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

# link flucoma
target_link_libraries(${ACOREX_NAME} PRIVATE FLUID_DECOMPOSITION)
target_compile_options(${ACOREX_NAME} PRIVATE ${FLUID_ARCH})

# copy app data into bin/
add_custom_command(TARGET ${ACOREX_NAME} POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
        "${CMAKE_CURRENT_SOURCE_DIR}/data"
        "$<TARGET_FILE_DIR:${ACOREX_NAME}>/data"
    COMMENT "Copying data directory to output folder..."
)

# installation
# configure_file(data/icon.png data/icon.png COPYONLY)
# message("${CMAKE_INSTALL_BINDIR}")
# install(DIRECTORY data TYPE BIN) # DESTINATION ${CMAKE_SOURCE_DIR}/bin)
# install(TARGETS ${ACOREX_NAME} RUNTIME)

# done
execute_process(COMMAND 
  ${CMAKE_COMMAND} -E env CLICOLOR_FORCE=1
  ${CMAKE_COMMAND} -E cmake_echo_color --blue --bold "ACorEx build version - ${ACOREX_VERSION_STRING}"
)