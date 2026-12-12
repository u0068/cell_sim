package graphics

import im "../lib/odin_imgui"

import "vendor:glfw"

draw_ui :: proc() {

    im.ShowDemoWindow()

    if im.Begin("Window containing a quit button") {
        if im.Button("The quit button in question") {
            glfw.SetWindowShouldClose(state.window, true)
        }
    }
    im.End()

}