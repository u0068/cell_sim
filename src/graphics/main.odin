package cell_sim

import    "base:runtime"

import mu "vendor:microui"

import graphics "graphics"

state := struct {
    ctx:             runtime.Context,

    mu_ctx:          mu.Context,
    log_buf:         [1<<16]byte,
    log_buf_len:     int,
    log_buf_updated: bool,
    bg:              mu.Color,

    os:              graphics.OS,
    renderer:        graphics.Renderer,

    cursor:          [2]i32,
}{
    bg = {90, 95, 100, 255},
}

main :: proc() {
    state.ctx = context

    mu.init(&state.mu_ctx, graphics.os_set_clipboard, graphics.os_get_clipboard, nil)
    state.mu_ctx.text_width  = mu.default_atlas_text_width
    state.mu_ctx.text_height = mu.default_atlas_text_height

    graphics.os_init(state)
    graphics.r_init_and_run()
}

frame :: proc(dt: f32) {
    free_all(context.temp_allocator)

    mc := &state.mu_ctx

    mu.begin(mc)

    graphics.demo_windows(mc)

    mu.end(mc)

    graphics.r_render()
}