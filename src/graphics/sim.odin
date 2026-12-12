package graphics

import sim "../simulation"

import "vendor:wgpu"

render_cell :: proc(cell : sim.Cell) {

}

render_cells :: proc(world : sim.World) {

    for cell in world.cells {
        render_cell(cell)
    }
}