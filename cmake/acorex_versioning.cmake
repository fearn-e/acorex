include_guard(GLOBAL)

set(ACorEx_VERSION 
  ${ACorEx_VERSION_MAJOR}.${ACorEx_VERSION_MINOR}.${ACorEx_VERSION_PATCH} 
)

if(CMAKE_BUILD_TYPE STREQUAL Release AND BUILD_STABLE)
  set(ACOREX_VERSION_STRING "STABLE")
elseif(CMAKE_BUILD_TYPE STREQUAL Release)
  set(ACOREX_VERSION_STRING "DEVELOPMENT")
elseif(CMAKE_BUILD_TYPE STREQUAL Debug)
  set(ACOREX_VERSION_STRING "DEBUG")
else()
  message(FATAL_ERROR "Incorrect build type setup")
endif()

set(ACOREX_VERSION_STRING "${ACorEx_VERSION} ${ACOREX_VERSION_STRING}")

configure_file(cmake/AcorexVersion.h.in versioning/AcorexVersion.h)

execute_process(COMMAND 
  ${CMAKE_COMMAND} -E env CLICOLOR_FORCE=1
  ${CMAKE_COMMAND} -E cmake_echo_color --yellow --bold "ACorEx build version - ${ACOREX_VERSION_STRING}"
)
execute_process(COMMAND 
  ${CMAKE_COMMAND} -E env CLICOLOR_FORCE=1
  ${CMAKE_COMMAND} -E cmake_echo_color --green --bold "ACorEx build version - ${ACOREX_VERSION_STRING}"
)
execute_process(COMMAND 
  ${CMAKE_COMMAND} -E env CLICOLOR_FORCE=1
  ${CMAKE_COMMAND} -E cmake_echo_color --red --bold "ACorEx build version - ${ACOREX_VERSION_STRING}"
)

execute_process(COMMAND ${CMAKE_COMMAND} -E sleep 0.75)