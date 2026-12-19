function(camera_stream_get_git_version SOURCE_DIR OUTPUT_VARIABLE)
    find_package(Git REQUIRED)
    execute_process(
        COMMAND "${GIT_EXECUTABLE}" describe --tags --long --always --dirty --match "v[0-9]*"
        WORKING_DIRECTORY "${SOURCE_DIR}"
        RESULT_VARIABLE CAMERA_STREAM_GIT_RESULT
        OUTPUT_VARIABLE CAMERA_STREAM_GIT_DESCRIPTION
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_VARIABLE CAMERA_STREAM_GIT_ERROR
    )

    if(NOT CAMERA_STREAM_GIT_RESULT EQUAL 0)
        message(FATAL_ERROR "Unable to determine package version from Git: ${CAMERA_STREAM_GIT_ERROR}")
    endif()

    set(CAMERA_STREAM_IS_DIRTY FALSE)
    if(CAMERA_STREAM_GIT_DESCRIPTION MATCHES "-dirty$")
        set(CAMERA_STREAM_IS_DIRTY TRUE)
        string(REGEX REPLACE "-dirty$" "" CAMERA_STREAM_GIT_DESCRIPTION "${CAMERA_STREAM_GIT_DESCRIPTION}")
    endif()

    if(CAMERA_STREAM_GIT_DESCRIPTION MATCHES "^(v[0-9][A-Za-z0-9.+~-]*)-([0-9]+)-g([0-9a-f]+)$")
        set(CAMERA_STREAM_DESCRIBED_TAG "${CMAKE_MATCH_1}")
        set(CAMERA_STREAM_TAG_DISTANCE "${CMAKE_MATCH_2}")
        set(CAMERA_STREAM_GIT_HASH "${CMAKE_MATCH_3}")
        string(REGEX REPLACE "^v" "" CAMERA_STREAM_TAG_VERSION "${CAMERA_STREAM_DESCRIBED_TAG}")
        if(CAMERA_STREAM_TAG_DISTANCE EQUAL 0)
            set(CAMERA_STREAM_VERSION "${CAMERA_STREAM_TAG_VERSION}")
        else()
            set(CAMERA_STREAM_VERSION "${CAMERA_STREAM_TAG_VERSION}+${CAMERA_STREAM_TAG_DISTANCE}.g${CAMERA_STREAM_GIT_HASH}")
        endif()
    elseif(CAMERA_STREAM_GIT_DESCRIPTION MATCHES "^([0-9a-f]+)$")
        set(CAMERA_STREAM_GIT_HASH "${CMAKE_MATCH_1}")
        execute_process(
            COMMAND "${GIT_EXECUTABLE}" rev-list --count HEAD
            WORKING_DIRECTORY "${SOURCE_DIR}"
            RESULT_VARIABLE CAMERA_STREAM_REV_COUNT_RESULT
            OUTPUT_VARIABLE CAMERA_STREAM_REV_COUNT
            OUTPUT_STRIP_TRAILING_WHITESPACE
            ERROR_VARIABLE CAMERA_STREAM_REV_COUNT_ERROR
        )
        if(NOT CAMERA_STREAM_REV_COUNT_RESULT EQUAL 0)
            message(FATAL_ERROR "Unable to determine Git revision count: ${CAMERA_STREAM_REV_COUNT_ERROR}")
        endif()
        set(CAMERA_STREAM_VERSION "0.0.0+${CAMERA_STREAM_REV_COUNT}.g${CAMERA_STREAM_GIT_HASH}")
    else()
        message(FATAL_ERROR "Unexpected Git description '${CAMERA_STREAM_GIT_DESCRIPTION}'")
    endif()

    if(CAMERA_STREAM_IS_DIRTY)
        string(APPEND CAMERA_STREAM_VERSION "~dirty")
    endif()

    if(NOT CAMERA_STREAM_VERSION MATCHES "^[0-9][A-Za-z0-9.+~-]*$")
        message(FATAL_ERROR "Git version '${CAMERA_STREAM_VERSION}' is not valid for a Debian package")
    endif()

    set("${OUTPUT_VARIABLE}" "${CAMERA_STREAM_VERSION}" PARENT_SCOPE)
endfunction()
