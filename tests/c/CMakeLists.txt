set(OCAH_COV_SOURCES
  "${CMAKE_SOURCE_DIR}/src/ffi/cah_ocaml_alloc.c"
  "${CMAKE_SOURCE_DIR}/src/ffi/cah_ocaml_bridge.c"
  "${CMAKE_SOURCE_DIR}/src/ffi/cah_ocaml_callbacks.c"
  "${CMAKE_SOURCE_DIR}/src/ffi/generated/cah_raw_stubs.c"
)

add_library(cah_ffi_standalone STATIC
  ${OCAH_COV_SOURCES}
  "${CMAKE_CURRENT_SOURCE_DIR}/mock_ocaml_runtime.c"
  "${CMAKE_CURRENT_SOURCE_DIR}/mock_loopback_server.c"
)
set_target_properties(cah_ffi_standalone PROPERTIES
  C_STANDARD 90
  C_STANDARD_REQUIRED ON
  C_EXTENSIONS OFF
)
target_include_directories(cah_ffi_standalone PUBLIC
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${CMAKE_SOURCE_DIR}/src/ffi"
  "${CMAKE_SOURCE_DIR}/src/ffi/generated"
  "${C_ABSTRACT_HTTP_SOURCE_DIR}/include"
  "${C_ABSTRACT_HTTP_SOURCE_DIR}/include/c_abstract_http"
)
target_compile_definitions(cah_ffi_standalone PUBLIC
  CDD_OCAML_STUB_STANDALONE=1
  CDD_OCAML_HAS_STUBS_HEADER=1
  CAH_OCAML_TEST_FAULT_INJECT=1
  C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS=1
  C_ABSTRACT_HTTP_ENABLE_SSE=1
  C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION=1
  CDD_OCAML_MALLOC=cah_ocaml_malloc
  CDD_OCAML_FREE_HEAP=cah_ocaml_free
)
if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
  target_compile_options(cah_ffi_standalone PRIVATE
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
  if(OCAH_ENABLE_C_COVERAGE)
    target_compile_options(cah_ffi_standalone PUBLIC --coverage -O0 -g)
    target_link_options(cah_ffi_standalone PUBLIC --coverage)
  endif()
endif()
target_link_libraries(cah_ffi_standalone PUBLIC c-abstract-http)
if(APPLE)
  target_link_libraries(cah_ffi_standalone PUBLIC
    "-framework Foundation"
    "-framework CFNetwork"
    "-framework Security"
    pthread
  )
elseif(WIN32)
  target_link_libraries(cah_ffi_standalone PUBLIC
    winhttp
    wininet
    ws2_32
    crypt32
    secur32
    advapi32
    shlwapi
    bcrypt
    pthread
  )
elseif(UNIX)
  target_link_libraries(cah_ffi_standalone PUBLIC pthread m dl)
endif()

foreach(_TEST_NAME test_abi_parity test_cah_ocaml_bridge)
  add_executable(${_TEST_NAME} "${CMAKE_CURRENT_SOURCE_DIR}/${_TEST_NAME}.c")
  set_target_properties(${_TEST_NAME} PROPERTIES
    C_STANDARD 90
    C_STANDARD_REQUIRED ON
    C_EXTENSIONS OFF
  )
  if(CMAKE_C_COMPILER_ID MATCHES "GNU|Clang|AppleClang")
    target_compile_options(${_TEST_NAME} PRIVATE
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
  target_link_libraries(${_TEST_NAME} PRIVATE cah_ffi_standalone)
  add_test(NAME ${_TEST_NAME} COMMAND ${_TEST_NAME})
endforeach()

set_tests_properties(test_abi_parity PROPERTIES
  ENVIRONMENT "CAH_OAUTH2_REDIRECT=GET /?code=ok&state=st HTTP/1.1"
)
