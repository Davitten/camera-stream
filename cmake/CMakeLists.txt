include(mjpegStreamer.cmake)

set(CAMERA_STREAM_GENERATED_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
set(CAMERA_STREAM_VERSION_SOURCE "${CAMERA_STREAM_GENERATED_DIR}/camera_stream_version.cpp")
set(CAMERA_STREAM_VERSION_CMAKE "${CAMERA_STREAM_GENERATED_DIR}/camera_stream_version.cmake")
set_source_files_properties("${CAMERA_STREAM_VERSION_SOURCE}" PROPERTIES GENERATED TRUE)

add_custom_target(camera-stream-version
    COMMAND "${CMAKE_COMMAND}"
        "-DSOURCE_DIR=${PROJECT_SOURCE_DIR}"
        "-DOUTPUT_SOURCE=${CAMERA_STREAM_VERSION_SOURCE}"
        "-DOUTPUT_VERSION=${CAMERA_STREAM_VERSION_CMAKE}"
        -P "${CMAKE_CURRENT_LIST_DIR}/GenerateVersion.cmake"
    BYPRODUCTS "${CAMERA_STREAM_VERSION_SOURCE}" "${CAMERA_STREAM_VERSION_CMAKE}"
    VERBATIM
)

add_executable(camera-stream
    "${PROJECT_SOURCE_DIR}/src/main.cpp"
    "${PROJECT_SOURCE_DIR}/src/version.hpp"
    "${CAMERA_STREAM_VERSION_SOURCE}"
)
add_dependencies(camera-stream camera-stream-version)
target_include_directories(camera-stream PRIVATE "${PROJECT_SOURCE_DIR}/src")
target_link_libraries(camera-stream PRIVATE ${OpenCV_LIBS} realsense2::realsense2 nadjieb_mjpeg_streamer::nadjieb_mjpeg_streamer)
set_target_properties(camera-stream PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}")

install(TARGETS camera-stream
    RUNTIME DESTINATION /usr/local/bin
)
install(FILES "${PROJECT_SOURCE_DIR}/camera-stream.service" DESTINATION /usr/lib/systemd/system)

set(CPACK_GENERATOR DEB)
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "RealSense camera MJPEG streaming service")
set(CPACK_DEBIAN_PACKAGE_MAINTAINER "Davitten <ma.davidsen1@gmail.com>")
set(CPACK_DEBIAN_FILE_NAME DEB-DEFAULT)
set(CPACK_DEBIAN_PACKAGE_SECTION "video")
set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS OFF)
set(CPACK_PROJECT_CONFIG_FILE "${CMAKE_CURRENT_BINARY_DIR}/CPackProjectConfig.cmake")
configure_file(CPackProjectConfig.cmake.in "${CPACK_PROJECT_CONFIG_FILE}" @ONLY)
include(CPack)