if(NOT DEFINED SOURCE_DIR OR NOT DEFINED OUTPUT_SOURCE OR NOT DEFINED OUTPUT_VERSION)
    message(FATAL_ERROR "SOURCE_DIR, OUTPUT_SOURCE, and OUTPUT_VERSION are required")
endif()

include("${CMAKE_CURRENT_LIST_DIR}/GitVersion.cmake")
camera_stream_get_git_version("${SOURCE_DIR}" CAMERA_STREAM_VERSION)

get_filename_component(OUTPUT_DIRECTORY "${OUTPUT_SOURCE}" DIRECTORY)
file(MAKE_DIRECTORY "${OUTPUT_DIRECTORY}")
configure_file(
    "${SOURCE_DIR}/src/version.cpp.in"
    "${OUTPUT_SOURCE}"
    @ONLY
)
file(WRITE "${OUTPUT_VERSION}" "set(CAMERA_STREAM_VERSION \"${CAMERA_STREAM_VERSION}\")\n")

message(STATUS "camera-stream version: ${CAMERA_STREAM_VERSION}")
