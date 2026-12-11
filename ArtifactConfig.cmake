#------------------------------------------------------------------------------#
# Returns artifact version.
#
# The name of function must consist of folder name (clang) and postfix
# (_GetArtifactVersion). Otherwise the build process will fail.
#
# RET_VERSION [out]: Version of artifact in format X.Y.Z (version of clang-tidy)
#------------------------------------------------------------------------------#
function(clang_GetArtifactVersion RET_VERSION)

    execute_process(COMMAND clang-tidy --version
                    OUTPUT_VARIABLE ARTIFACT_VERSION
                    OUTPUT_STRIP_TRAILING_WHITESPACE)

    string(REGEX MATCH "[0-9]+\\.[0-9]+\\.[0-9]+" VERSION "${ARTIFACT_VERSION}")

    set(${RET_VERSION} "${VERSION}" PARENT_SCOPE)

endfunction()


#------------------------------------------------------------------------------#
# Initialize artifact for build.
#
# The name of function must consist of folder name (clang) and postfix
# (_ArtifactInit). Otherwise the build process will fail.
#
# Finds clang-tidy and clang-format in the binary part (searched through the
# folders, the layout of the package is not assumed), puts their folder on PATH
# and caches CLANG_TIDY_EXECUTABLE and CLANG_FORMAT_EXECUTABLE for the build.
# clang-tidy finds the built-in headers of clang (lib/clang/<major>/include)
# relative to its own folder, so the binary is used where it was found.
#
# ARTIFACT_BIN_PATH_ARG [in]: Path to the binary part of artifact
#------------------------------------------------------------------------------#
function(clang_ArtifactInit ARTIFACT_BIN_PATH_ARG)

    # NOTE: Function (and inclusion of this file by artifacts handler) has its
    # own variable scope - only PATH, cache and directory properties survive.

    if(${CMAKE_HOST_SYSTEM_NAME} STREQUAL "Windows")
        set(EXECUTABLE_SUFFIX ".exe")
        set(PATH_SEPARATOR    ";")
    else()
        set(EXECUTABLE_SUFFIX "")
        set(PATH_SEPARATOR    ":")
    endif()

    set(TOOL_DIRS "")

    foreach(TOOL_NAME IN ITEMS "clang-tidy" "clang-format")

        # The pattern matches also other files with the same ending
        # (e.g. run-clang-tidy), only the exact name is taken
        file(GLOB_RECURSE TOOL_FOUND_FILES "${ARTIFACT_BIN_PATH_ARG}/*${TOOL_NAME}${EXECUTABLE_SUFFIX}")

        set(TOOL_PATH "")

        foreach(FOUND_FILE IN LISTS TOOL_FOUND_FILES)
            get_filename_component(FOUND_FILE_NAME "${FOUND_FILE}" NAME)
            if(FOUND_FILE_NAME STREQUAL "${TOOL_NAME}${EXECUTABLE_SUFFIX}")
                set(TOOL_PATH "${FOUND_FILE}")
                break()
            else()
                # Other file with the same ending - no action required
            endif()
        endforeach()

        if(TOOL_PATH STREQUAL "")
            message(FATAL_ERROR "${TOOL_NAME}${EXECUTABLE_SUFFIX} not found in ${ARTIFACT_BIN_PATH_ARG}")
        else()
            message(STATUS "${TOOL_NAME} executable found: ${TOOL_PATH}")
        endif()

        get_filename_component(TOOL_DIR "${TOOL_PATH}" DIRECTORY)
        list(APPEND TOOL_DIRS "${TOOL_DIR}")

        # CLANG_TIDY_EXECUTABLE / CLANG_FORMAT_EXECUTABLE - FORCE, so a stale
        # path cached by an earlier configure (other version) is replaced
        string(TOUPPER "${TOOL_NAME}" TOOL_VARIABLE)
        string(REPLACE "-" "_" TOOL_VARIABLE "${TOOL_VARIABLE}_EXECUTABLE")

        if(NOT CMAKE_SCRIPT_MODE_FILE)
            set(${TOOL_VARIABLE} "${TOOL_PATH}" CACHE FILEPATH "${TOOL_NAME} of the artifact clang" FORCE)
        else()
            # Script mode has no cache - the tool is found through PATH
        endif()

    endforeach()

    list(REMOVE_DUPLICATES TOOL_DIRS)

    foreach(TOOL_DIR IN LISTS TOOL_DIRS)
        set(ENV{PATH} "${TOOL_DIR}${PATH_SEPARATOR}$ENV{PATH}")
    endforeach()

endfunction()
