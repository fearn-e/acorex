include_guard(GLOBAL)

set(ACOREX_DEPS_ERROR OFF)

if(NOT ACOREX_DEPS_FOLDER)
  set(ACOREX_DEPS_FOLDER "${CMAKE_CURRENT_SOURCE_DIR}/deps" CACHE PATH "")
endif()

if(NOT ACOREX_CLEAN_DEPS)
  set(ACOREX_CLEAN_DEPS OFF)
endif()

if(NOT EXISTS "${ACOREX_DEPS_FOLDER}")
  message(WARNING "ACOREX_DEBUG - Dependencies folder does not exist, forcing downloads.")
  set(ACOREX_CLEAN_DEPS ON)
elseif(EXISTS "${ACOREX_DEPS_FOLDER}" AND ACOREX_CLEAN_DEPS)
  message(WARNING "ACOREX_DEBUG - Downloads forced, deleting existing deps folder.")
  file(REMOVE_RECURSE "${ACOREX_DEPS_FOLDER}")
endif()

if(NOT EXISTS ${ACOREX_DEPS_FOLDER})
  file(MAKE_DIRECTORY "${ACOREX_DEPS_FOLDER}")
endif()

#custom clone function
function(clone_dep_if_missing depPath depRepoUrl depBranch depHistory)
  if(depHistory STREQUAL "blobless")
    set(historyOption "--filter=blob:none")
  elseif(depHistory STREQUAL "depth1")
    set(historyOption --depth 1)
  elseif(depHistory STREQUAL "full")
    set(historyOption "")
  else()
    message(WARNING "incorrect history option (${depHistory}) set for dependency (${depRepoUrl})")
    set(ACOREX_DEPS_ERROR ON)
    return()
  endif()

  if(NOT EXISTS ${depPath})
    message("-----------------------------------------")
    message(STATUS "running command: git -c advice.detachedHead=false clone ${historyOption} -b ${depBranch} ${depRepoUrl} ${depPath}")
    execute_process(COMMAND git -c advice.detachedHead=false clone ${historyOption} -b ${depBranch} ${depRepoUrl} "${depPath}")
  else()
    get_filename_component(depName ${depPath} NAME)
    message(STATUS "Skipping ${depName} download...")
    message(VERBOSE "${depPath}")
  endif()
endfunction()

#--- dependency paths ---

set(FLUID_PATH                "${ACOREX_DEPS_FOLDER}/flucoma-core"      CACHE PATH "")

set(HISS_PATH                 "${ACOREX_DEPS_FOLDER}/hisstools_library" CACHE PATH "")
set(JSON_DOWNLOAD_PATH        "${ACOREX_DEPS_FOLDER}/json.tar.xz"                    )
set(JSON_PATH                 "${ACOREX_DEPS_FOLDER}/json"              CACHE PATH "")
set(EIGEN_PATH                "${ACOREX_DEPS_FOLDER}/eigen"             CACHE PATH "")
set(SPECTRA_PATH              "${ACOREX_DEPS_FOLDER}/spectra"           CACHE PATH "")
set(MEMORY_PATH               "${ACOREX_DEPS_FOLDER}/memory"            CACHE PATH "")
set(FMT_PATH                  "${ACOREX_DEPS_FOLDER}/fmt"               CACHE PATH "")

#--- of ---
if(NOT OF_ROOT)
  set(OF_ROOT "${ACOREX_DEPS_FOLDER}/openframeworks"  CACHE PATH "")
  if(NOT EXISTS "${OF_ROOT}")
    set(ACOREX_OF_LIBS_MISSING ON CACHE BOOL "" FORCE)
  endif()
  clone_dep_if_missing("${OF_ROOT}"   https://github.com/fearn-e/openframeworks         acorex    blobless)
endif()

if(ACOREX_OF_LIBS_MISSING OR ACOREX_DOWNLOAD_OF_LIBS)
  if(MSVC)
    execute_process(COMMAND
      bash "${OF_ROOT}/scripts/vs/download_libs.sh" -b
    )
  else()
    execute_process(COMMAND
      bash "${OF_ROOT}/scripts/dev/download_libs.sh" -b
    )
  endif()
  set(ACOREX_DOWNLOAD_OF_LIBS OFF CACHE BOOL "" FORCE)
  set(ACOREX_OF_LIBS_MISSING OFF CACHE BOOL "" FORCE)
else()
  message(STATUS "Skipping OF lib download...")
endif()

#--- of addons ---
clone_dep_if_missing("${OF_ROOT}/addons/ofxDropdown"          https://github.com/fearn-e/ofxDropdown            master    blobless)
clone_dep_if_missing("${OF_ROOT}/addons/ofxAudioFile"         https://github.com/fearn-e/ofxAudioFile           master    blobless)
clone_dep_if_missing("${OF_ROOT}/addons/ofxMidi"              https://github.com/fearn-e/ofxMidi                master    blobless)

#--- flucoma ---
clone_dep_if_missing("${FLUID_PATH}"                          https://github.com/fearn-e/flucoma-core           acorex    blobless)

#--- flucoma dependencies ---
clone_dep_if_missing("${HISS_PATH}"                           https://github.com/AlexHarker/HISSTools_Library   main      full)
execute_process(
  COMMAND git rev-parse --short HEAD
  WORKING_DIRECTORY "${HISS_PATH}"
  OUTPUT_VARIABLE HISS_GIT_HASH
  OUTPUT_STRIP_TRAILING_WHITESPACE
)
set(HISS_DESIRED_GIT_HASH f3292ad)
if(NOT ${HISS_DESIRED_GIT_HASH} STREQUAL ${HISS_GIT_HASH})
  execute_process(
    COMMAND git -c advice.detachedHead=false checkout ${HISS_DESIRED_GIT_HASH}
    WORKING_DIRECTORY "${HISS_PATH}"
  )
endif()
file(DOWNLOAD
  https://github.com/nlohmann/json/releases/download/v3.11.3/json.tar.xz
  "${JSON_DOWNLOAD_PATH}"
)
file(ARCHIVE_EXTRACT
  INPUT "${JSON_DOWNLOAD_PATH}"
  DESTINATION "${ACOREX_DEPS_FOLDER}"
)
clone_dep_if_missing("${EIGEN_PATH}"                          https://gitlab.com/libeigen/eigen.git             3.4.0     depth1)
clone_dep_if_missing("${SPECTRA_PATH}"                        https://github.com/yixuan/spectra                 v1.0.1    depth1)
clone_dep_if_missing("${MEMORY_PATH}"                         https://github.com/foonathan/memory.git           main      depth1)
clone_dep_if_missing("${FMT_PATH}"                            https://github.com/fmtlib/fmt                     main      depth1)

message("-----------------------------------------")