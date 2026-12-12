package main

import im "lib/odin_imgui"

import "vendor:glfw"

import "graphics"
import sim "simulation"

main :: proc() {

	graphics.imgui_setup()
	defer graphics.imgui_cleanup()

	io := im.GetIO()
	io.ConfigFlags += { .NavEnableKeyboard, .NavEnableGamepad }

	world := sim.World{}
	append(&world.cells, sim.Cell{
		pos = {0.0, 0.0},
		radius = 10.0,
		col = {0.2, 1.0, 0.5}, // Light greenish
	})

	for !glfw.WindowShouldClose(graphics.state.window) {
		glfw.PollEvents()

		graphics.render_cells(world)

		if graphics.state.device == nil {
			continue
		}

		graphics.render_ui(io)
	}
}