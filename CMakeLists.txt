cmake_minimum_required(VERSION 3.15...3.31)

if(CMAKE_HOST_APPLE AND (NOT CMAKE_SYSTEM_NAME OR CMAKE_SYSTEM_NAME STREQUAL "Darwin") AND NOT CMAKE_TOOLCHAIN_FILE)
  if(NOT CMAKE_OSX_DEPLOYMENT_TARGET)
    set(CMAKE_OSX_DEPLOYMENT_TARGET "10.15" CACHE STRING "Minimum macOS deployment target")
  endif()
  if(NOT CMAKE_OSX_SYSROOT)
    execute_process(
      COMMAND xcrun --show-sdk-path
      OUTPUT_VARIABLE _OCAH_MACOS_SDK
      OUTPUT_STRIP_TRAILING_WHITESPACE
      ERROR_QUIET
    )
    if(_OCAH_MACOS_SDK AND EXISTS "${_OCAH_MACOS_SDK}")
      set(CMAKE_OSX_SYSROOT "${_OCAH_MACOS_SDK}" CACHE PATH "macOS SDK sysroot")
    endif()
  endif()
endif()

project(ocaml-abstract-http-ffi LANGUAGES C)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(C_ABSTRACT_HTTP_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../c-abstract-http"
    CACHE PATH "Path to upstream c-abstract-http source repository")
option(OCAH_BUILD_C_TESTS "Build standalone C89 ABI and OOM fault-injection tests" OFF)
option(OCAH_ENABLE_C_COVERAGE "Enable gcov/llvm-cov coverage flags on src/ffi" OFF)

# Reuse local FetchContent source checkouts when available while keeping
# per-build-tree binary directories isolated across CMake build folders.
set(_OCAH_CACHE_ROOT "/Volumes/UserCache/deps/c-abstract-http_build-strict")
if(EXISTS "${_OCAH_CACHE_ROOT}")
  foreach(_ocah_dep IN ITEMS c_str_span c89stringutils cfs parson)
    string(TOUPPER "${_ocah_dep}" _ocah_dep_upper)
    if(NOT FETCHCONTENT_SOURCE_DIR_${_ocah_dep_upper}
       AND EXISTS "${_OCAH_CACHE_ROOT}/${_ocah_dep}-src/CMakeLists.txt")
      set(FETCHCONTENT_SOURCE_DIR_${_ocah_dep_upper}
          "${_OCAH_CACHE_ROOT}/${_ocah_dep}-src"
          CACHE PATH "Cached ${_ocah_dep} source checkout")
    endif()
  endforeach()
endif()

set(C_ABSTRACT_HTTP_BUILD_TESTING OFF CACHE BOOL "Disable upstream c-abstract-http tests" FORCE)
set(BUILD_TESTING_c-abstract-http OFF CACHE BOOL "Disable upstream c-abstract-http tests" FORCE)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "Build c-abstract-http static archive for bundling" FORCE)
set(C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS ON CACHE BOOL "Enable RFC 6455 WebSocket layer" FORCE)
set(C_ABSTRACT_HTTP_ENABLE_SSE ON CACHE BOOL "Enable WHATWG SSE layer" FORCE)
set(C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION ON CACHE BOOL "Enable CMP adapter layer" FORCE)

option(OCAH_FETCH_UPSTREAM_IF_MISSING
       "Automatically clone SamuelMarks/c-abstract-http when C_ABSTRACT_HTTP_SOURCE_DIR is missing"
       ON)

if(NOT EXISTS "${C_ABSTRACT_HTTP_SOURCE_DIR}/CMakeLists.txt")
  if(OCAH_FETCH_UPSTREAM_IF_MISSING)
    set(_OCAH_FALLBACK_CAH_DIR "${CMAKE_BINARY_DIR}/_deps/c-abstract-http-src")
    if(NOT EXISTS "${_OCAH_FALLBACK_CAH_DIR}/CMakeLists.txt")
      find_package(Git REQUIRED)
      file(MAKE_DIRECTORY "${CMAKE_BINARY_DIR}/_deps")
      message(STATUS "Cloning upstream c-abstract-http into ${_OCAH_FALLBACK_CAH_DIR}...")
      execute_process(
        COMMAND "${GIT_EXECUTABLE}" clone --depth 1
                "https://github.com/SamuelMarks/c-abstract-http.git"
                "${_OCAH_FALLBACK_CAH_DIR}"
        RESULT_VARIABLE _OCAH_GIT_RC
      )
      if(NOT _OCAH_GIT_RC EQUAL 0)
        message(FATAL_ERROR "Failed to clone https://github.com/SamuelMarks/c-abstract-http.git")
      endif()
    endif()
    set(C_ABSTRACT_HTTP_SOURCE_DIR "${_OCAH_FALLBACK_CAH_DIR}"
        CACHE PATH "Fetched upstream c-abstract-http source directory" FORCE)
  else()
    message(FATAL_ERROR "c-abstract-http not found at ${C_ABSTRACT_HTTP_SOURCE_DIR}")
  endif()
endif()

add_subdirectory("${C_ABSTRACT_HTTP_SOURCE_DIR}" "${CMAKE_CURRENT_BINARY_DIR}/c_abstract_http")
if(TARGET c-abstract-http AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
  target_compile_options(c-abstract-http PRIVATE -Wno-unused-variable)
endif()

# Locate OCaml 5.5 C headers (<caml/mlvalues.h>)
if(NOT OCAML_WHERE_DIR)
  find_program(OCAMLC_EXECUTABLE NAMES ocamlc HINTS /opt/homebrew/bin /usr/local/bin)
  if(OCAMLC_EXECUTABLE)
    execute_process(
      COMMAND "${OCAMLC_EXECUTABLE}" -where
      OUTPUT_VARIABLE _OCAML_WHERE_OUT
      OUTPUT_STRIP_TRAILING_WHITESPACE
      RESULT_VARIABLE _OCAML_WHERE_RC
    )
    if(_OCAML_WHERE_RC EQUAL 0 AND EXISTS "${_OCAML_WHERE_OUT}/caml/mlvalues.h")
      set(OCAML_WHERE_DIR "${_OCAML_WHERE_OUT}" CACHE PATH "OCaml standard library & C header path")
    endif()
  endif()
endif()

if(NOT OCAML_WHERE_DIR OR NOT EXISTS "${OCAML_WHERE_DIR}/caml/mlvalues.h")
  message(FATAL_ERROR "Could not locate <caml/mlvalues.h>; set -DOCAML_WHERE_DIR=/path/to/lib/ocaml")
endif()

add_subdirectory(src)

if(OCAH_BUILD_C_TESTS)
  enable_testing()
  add_subdirectory(tests/c)
endif()
