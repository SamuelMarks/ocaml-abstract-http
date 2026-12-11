set(OCAH_FFI_SOURCES
  "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_ocaml_alloc.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_ocaml_bridge.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/ffi/cah_ocaml_callbacks.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/ffi/generated/cah_raw_stubs.c"
)

add_library(cah_ocaml_ffi_objs OBJECT ${OCAH_FFI_SOURCES})
set_target_properties(cah_ocaml_ffi_objs PROPERTIES
  C_STANDARD 90
  C_STANDARD_REQUIRED ON
  C_EXTENSIONS OFF
  POSITION_INDEPENDENT_CODE ON
)

target_include_directories(cah_ocaml_ffi_objs PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}/ffi"
  "${CMAKE_CURRENT_SOURCE_DIR}/ffi/generated"
  "${C_ABSTRACT_HTTP_SOURCE_DIR}/include"
  "${C_ABSTRACT_HTTP_SOURCE_DIR}/include/c_abstract_http"
)
target_compile_definitions(cah_ocaml_ffi_objs PRIVATE
  C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS=1
  C_ABSTRACT_HTTP_ENABLE_SSE=1
  C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION=1
  CDD_OCAML_MALLOC=cah_ocaml_malloc
  CDD_OCAML_FREE_HEAP=cah_ocaml_free
)
target_include_directories(cah_ocaml_ffi_objs SYSTEM PRIVATE
  "${OCAML_WHERE_DIR}"
)

if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
  target_compile_options(cah_ocaml_ffi_objs PRIVATE
    -std=c89
    -pedantic
    -Wall
    -Wextra
    -Werror
    -Wstrict-prototypes
    -Wmissing-prototypes
    -Wold-style-definition
    -Wdeclaration-after-statement
    -Wnested-externs
    -Wshadow
    -Wpointer-arith
  )
endif()

if(OCAH_ENABLE_C_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
  target_compile_options(cah_ocaml_ffi_objs PRIVATE --coverage -O0 -g)
endif()

# Shared stub/foreign bundle (`dllc_abstract_http_bundle.{so,dll}` for Dune bytecode + ctypes.foreign)
if(WIN32)
  # On Windows (MinGW/MSVC), OCaml runtime symbols (`caml_*`) live in the host
  # executable or flexdll rather than an ELF/Mach-O dynamic lookup namespace.
  # Emit placeholder shared artifacts alongside the full static archive used by `ocamlopt`.
  set(_OCAH_WIN_SO "${CMAKE_CURRENT_BINARY_DIR}/dllc_abstract_http_bundle.so")
  set(_OCAH_WIN_DLL "${CMAKE_CURRENT_BINARY_DIR}/dllc_abstract_http_bundle.dll")
  set(_OCAH_STD_DYLIB "${CMAKE_CURRENT_BINARY_DIR}/libc_abstract_http_bundle.dll")
  add_custom_command(
    OUTPUT "${_OCAH_WIN_SO}" "${_OCAH_WIN_DLL}" "${_OCAH_STD_DYLIB}"
    COMMAND "${CMAKE_COMMAND}" -E touch "${_OCAH_WIN_SO}" "${_OCAH_WIN_DLL}" "${_OCAH_STD_DYLIB}"
    DEPENDS cah_ocaml_ffi_objs c-abstract-http
    COMMENT "Creating Windows stub placeholders alongside static foreign archive"
  )
  add_custom_target(c_abstract_http_bundle_shared
    DEPENDS "${_OCAH_WIN_SO}" "${_OCAH_WIN_DLL}" "${_OCAH_STD_DYLIB}"
  )
else()
  add_library(c_abstract_http_bundle_shared SHARED $<TARGET_OBJECTS:cah_ocaml_ffi_objs>)
  set_target_properties(c_abstract_http_bundle_shared PROPERTIES
    OUTPUT_NAME "c_abstract_http_bundle"
    PREFIX "dll"
    SUFFIX ".so"
  )
  target_link_libraries(c_abstract_http_bundle_shared PRIVATE c-abstract-http)
  if(APPLE)
    target_link_options(c_abstract_http_bundle_shared PRIVATE -Wl,-undefined,dynamic_lookup)
  endif()
  if(OCAH_ENABLE_C_COVERAGE AND CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
    target_link_options(c_abstract_http_bundle_shared PRIVATE --coverage)
  endif()

  # Also emit standard platform shared library symlink/copy (`libc_abstract_http_bundle.dylib`/`.so`) for Ctypes Dl.dlopen
  if(APPLE)
    set(_OCAH_STD_DYLIB "${CMAKE_CURRENT_BINARY_DIR}/libc_abstract_http_bundle.dylib")
  else()
    set(_OCAH_STD_DYLIB "${CMAKE_CURRENT_BINARY_DIR}/libc_abstract_http_bundle.so")
  endif()
  add_custom_command(
    OUTPUT "${_OCAH_STD_DYLIB}"
    COMMAND "${CMAKE_COMMAND}" -E copy "$<TARGET_FILE:c_abstract_http_bundle_shared>" "${_OCAH_STD_DYLIB}"
    DEPENDS c_abstract_http_bundle_shared
    COMMENT "Copying shared library for Ctypes Dl.dlopen"
  )
endif()

# Combined static archive (`libc_abstract_http_bundle.{a,lib}`) merging c-abstract-http, c89stringutils, cfs, and FFI objects
if(MSVC)
  set(_OCAH_STATIC_BUNDLE "${CMAKE_CURRENT_BINARY_DIR}/libc_abstract_http_bundle.lib")
else()
  set(_OCAH_STATIC_BUNDLE "${CMAKE_CURRENT_BINARY_DIR}/libc_abstract_http_bundle.a")
endif()
set(_OCAH_DEP_ARCHIVES "$<TARGET_FILE:c-abstract-http>")
if(TARGET c89stringutils)
  list(APPEND _OCAH_DEP_ARCHIVES "$<TARGET_FILE:c89stringutils>")
endif()
if(TARGET cfs)
  list(APPEND _OCAH_DEP_ARCHIVES "$<TARGET_FILE:cfs>")
endif()

if(APPLE)
  add_custom_command(
    OUTPUT "${_OCAH_STATIC_BUNDLE}"
    COMMAND /usr/bin/libtool -static -o "${_OCAH_STATIC_BUNDLE}"
            $<TARGET_OBJECTS:cah_ocaml_ffi_objs> ${_OCAH_DEP_ARCHIVES}
    DEPENDS cah_ocaml_ffi_objs c-abstract-http
    COMMAND_EXPAND_LISTS
    COMMENT "Bundling static foreign archive libc_abstract_http_bundle.a"
  )
elseif(MSVC)
  add_library(cah_ocaml_ffi_only STATIC $<TARGET_OBJECTS:cah_ocaml_ffi_objs>)
  add_custom_command(
    OUTPUT "${_OCAH_STATIC_BUNDLE}"
    COMMAND lib.exe /NOLOGO "/OUT:${_OCAH_STATIC_BUNDLE}"
            "$<TARGET_FILE:cah_ocaml_ffi_only>" ${_OCAH_DEP_ARCHIVES}
    DEPENDS cah_ocaml_ffi_only c-abstract-http
    COMMAND_EXPAND_LISTS
    COMMENT "Bundling static foreign archive libc_abstract_http_bundle.lib via MSVC lib.exe"
  )
else()
  set(_OCAH_EXTRACT_DIR "${CMAKE_CURRENT_BINARY_DIR}/bundle_objs")
  set(_OCAH_LIBS_FILE "${CMAKE_CURRENT_BINARY_DIR}/bundle_libs.txt")
  set(_OCAH_AR_HELPER "${CMAKE_CURRENT_BINARY_DIR}/bundle_ar.cmake")
  file(GENERATE
    OUTPUT "${_OCAH_LIBS_FILE}"
    CONTENT "$<TARGET_FILE:cah_ocaml_ffi_only>\n$<JOIN:${_OCAH_DEP_ARCHIVES},\n>\n"
  )
  file(WRITE "${_OCAH_AR_HELPER}" [=[
if(CMAKE_HOST_WIN32)
  if(AR AND NOT AR MATCHES "\\.[Ee][Xx][Ee]$" AND EXISTS "${AR}.exe")
    set(AR "${AR}.exe")
  endif()
  if(RANLIB AND NOT RANLIB MATCHES "\\.[Ee][Xx][Ee]$" AND EXISTS "${RANLIB}.exe")
    set(RANLIB "${RANLIB}.exe")
  endif()
endif()
file(REMOVE "${OUT}")
file(REMOVE_RECURSE "${EXTRACT_DIR}")
file(MAKE_DIRECTORY "${EXTRACT_DIR}")
file(STRINGS "${LIBS_FILE}" _libs)
set(_all_objs "")
set(_idx 0)
foreach(_lib IN LISTS _libs)
  if(_lib)
    set(_sub "${EXTRACT_DIR}/lib_${_idx}")
    file(MAKE_DIRECTORY "${_sub}")
    execute_process(
      COMMAND "${AR}" x "${_lib}"
      WORKING_DIRECTORY "${_sub}"
      RESULT_VARIABLE _x_rc
      OUTPUT_VARIABLE _x_out
      ERROR_VARIABLE _x_err
    )
    if(NOT _x_rc EQUAL 0)
      message(FATAL_ERROR "ar x ${_lib} failed (${_x_rc}): ${_x_out} ${_x_err}")
    endif()
    file(GLOB _sub_objs "${_sub}/*")
    list(SORT _sub_objs)
    foreach(_obj IN LISTS _sub_objs)
      if(NOT IS_DIRECTORY "${_obj}" AND NOT _obj MATCHES "(__\\.SYMDEF|/_)")
        list(APPEND _all_objs "${_obj}")
      endif()
    endforeach()
    math(EXPR _idx "${_idx} + 1")
  endif()
endforeach()
if(NOT _all_objs)
  message(FATAL_ERROR "No object files extracted from ${LIBS_FILE}")
endif()
execute_process(
  COMMAND "${AR}" qcs "${OUT}" ${_all_objs}
  RESULT_VARIABLE _ar_rc
  OUTPUT_VARIABLE _ar_out
  ERROR_VARIABLE _ar_err
)
if(NOT _ar_rc EQUAL 0)
  message(FATAL_ERROR "ar qcs ${OUT} failed (${_ar_rc}): ${_ar_out} ${_ar_err}")
endif()
if(RANLIB)
  execute_process(
    COMMAND "${RANLIB}" "${OUT}"
    RESULT_VARIABLE _rl_rc
    OUTPUT_VARIABLE _rl_out
    ERROR_VARIABLE _rl_err
  )
  if(NOT _rl_rc EQUAL 0)
    message(FATAL_ERROR "ranlib ${OUT} failed (${_rl_rc}): ${_rl_out} ${_rl_err}")
  endif()
endif()
file(REMOVE_RECURSE "${EXTRACT_DIR}")
]=])
  add_library(cah_ocaml_ffi_only STATIC $<TARGET_OBJECTS:cah_ocaml_ffi_objs>)
  set(_OCAH_BUNDLE_DEPS cah_ocaml_ffi_only c-abstract-http "${_OCAH_AR_HELPER}")
  if(TARGET c89stringutils)
    list(APPEND _OCAH_BUNDLE_DEPS c89stringutils)
  endif()
  if(TARGET cfs)
    list(APPEND _OCAH_BUNDLE_DEPS cfs)
  endif()
  add_custom_command(
    OUTPUT "${_OCAH_STATIC_BUNDLE}"
    COMMAND "${CMAKE_COMMAND}"
            "-DAR=${CMAKE_AR}"
            "-DRANLIB=${CMAKE_RANLIB}"
            "-DOUT=${_OCAH_STATIC_BUNDLE}"
            "-DEXTRACT_DIR=${_OCAH_EXTRACT_DIR}"
            "-DLIBS_FILE=${_OCAH_LIBS_FILE}"
            -P "${_OCAH_AR_HELPER}"
    DEPENDS ${_OCAH_BUNDLE_DEPS}
    VERBATIM
    COMMENT "Bundling static foreign archive libc_abstract_http_bundle.a"
  )
endif()

add_custom_target(c_abstract_http_bundle_all ALL
  DEPENDS "${_OCAH_STATIC_BUNDLE}" "${_OCAH_STD_DYLIB}" c_abstract_http_bundle_shared
)

# Emit Dune `c_library_flags.sexp` for native OS frameworks & system libraries
set(_OCAH_SEXP_OUT "${CMAKE_BINARY_DIR}/c_library_flags.sexp")
if(APPLE)
  file(WRITE "${_OCAH_SEXP_OUT}" "(-Wl,-framework,Foundation -Wl,-framework,CFNetwork -Wl,-framework,Security -lpthread)\n")
elseif(WIN32)
  file(WRITE "${_OCAH_SEXP_OUT}" "(-lwinhttp -lwininet -lws2_32 -lcrypt32 -lsecur32 -ladvapi32 -lshlwapi -lbcrypt -lpthread)\n")
else()
  file(WRITE "${_OCAH_SEXP_OUT}" "(-lcurl -lpthread -ldl -lm)\n")
endif()
