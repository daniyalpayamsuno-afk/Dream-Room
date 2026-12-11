cmake_minimum_required(VERSION 3.22)
project(DreamRoom VERSION 1.0.0 LANGUAGES C CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Compile every C++ source as UTF-8 so non-ASCII text never depends on the machine code page.
# The flag is restricted to CXX: passing it to the resource compiler (which handles the version
# resource of the VST3) makes rc.exe fail. The sources are kept ASCII-only as well, see
# Tools/check_source_encoding.py.
if(MSVC)
  add_compile_options("$<$<COMPILE_LANGUAGE:CXX>:/utf-8>")
endif()

option(DREAMROOM_DSP_ONLY "Build standalone DSP tests without JUCE" OFF)
add_executable(DreamRoomDSPTests Tests/DSPTests.cpp)
target_include_directories(DreamRoomDSPTests PRIVATE DSP Presets)
enable_testing()
add_test(NAME DreamRoomDSPTests COMMAND DreamRoomDSPTests)

find_package(Python3 COMPONENTS Interpreter QUIET)
if(Python3_Interpreter_FOUND)
  add_test(NAME DreamRoomSourceEncoding
           COMMAND ${Python3_EXECUTABLE} ${CMAKE_CURRENT_SOURCE_DIR}/Tools/check_source_encoding.py)
endif()

if(DREAMROOM_DSP_ONLY)
  return()
endif()
include(FetchContent)
set(DREAMROOM_JUCE_DIR "" CACHE PATH "Optional local JUCE source checkout")
if(DREAMROOM_JUCE_DIR)
  add_subdirectory("${DREAMROOM_JUCE_DIR}" "${CMAKE_BINARY_DIR}/JUCE")
else()
  FetchContent_Declare(JUCE GIT_REPOSITORY https://github.com/juce-framework/JUCE.git GIT_TAG 8.0.8 GIT_SHALLOW TRUE)
  FetchContent_MakeAvailable(JUCE)
endif()
set(formats VST3)
if(APPLE)
  set(formats AU)
endif()
file(GLOB artwork CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/Assets/*.png")
juce_add_binary_data(DreamRoomArtwork SOURCES ${artwork})
juce_add_plugin(DreamRoom
 COMPANY_NAME "D.A PRODUCTION" BUNDLE_ID "com.daproduction.dreamroom"
 PLUGIN_MANUFACTURER_CODE DaPr PLUGIN_CODE DrRm PRODUCT_NAME "DREAM ROOM"
 FORMATS ${formats} IS_SYNTH FALSE NEEDS_MIDI_INPUT FALSE NEEDS_MIDI_OUTPUT FALSE
 IS_MIDI_EFFECT FALSE EDITOR_WANTS_KEYBOARD_FOCUS TRUE COPY_PLUGIN_AFTER_BUILD FALSE
 VST3_CATEGORIES Fx Reverb AU_MAIN_TYPE kAudioUnitType_Effect)
juce_generate_juce_header(DreamRoom)
target_sources(DreamRoom PRIVATE Source/PluginProcessor.cpp Source/PluginEditor.cpp)
target_include_directories(DreamRoom PRIVATE DSP GUI Presets)
target_compile_definitions(DreamRoom PUBLIC JUCE_WEB_BROWSER=0 JUCE_USE_CURL=0 JUCE_VST3_CAN_REPLACE_VST2=0)
target_link_libraries(DreamRoom PRIVATE DreamRoomArtwork juce::juce_audio_utils juce::juce_dsp PUBLIC juce::juce_recommended_config_flags juce::juce_recommended_lto_flags)
if(MSVC)
  target_compile_options(DreamRoom PRIVATE "$<$<COMPILE_LANGUAGE:CXX>:/utf-8>")
endif()
