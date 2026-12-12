package graphics

import im "../lib/odin_imgui"
import "../lib/odin_imgui/imgui_impl_glfw"
import "../lib/odin_imgui/imgui_impl_wgpu"

import "base:runtime"

import "core:fmt"
import "core:os"
import "core:math/linalg"

import "vendor:glfw"
import "vendor:wgpu"
import "vendor:wgpu/glfwglue"

state : struct {
    ctx:                runtime.Context,
    window:             glfw.WindowHandle,
    instance:           wgpu.Instance,
    adapter:            wgpu.Adapter,
    device:             wgpu.Device,
    surface:            wgpu.Surface,
    queue:              wgpu.Queue,
    config:             wgpu.SurfaceConfiguration,
    module:             wgpu.ShaderModule,
    pipeline:           wgpu.RenderPipeline,
    pipeline_layout:    wgpu.PipelineLayout,
}

setup :: proc() {
    state.ctx = context

    assert(glfw.Init() == true)

    glfw.WindowHint(glfw.CLIENT_API, glfw.NO_API)
    state.window = glfw.CreateWindow(1280, 720, "Dear ImGui GLFW+WebGPU example", nil, nil)
    assert(state.window != nil)

    im.CHECKVERSION()
    im.CreateContext()

    im.StyleColorsDark()

    assert(imgui_impl_glfw.InitForOther(state.window, true))

    state.instance = wgpu.CreateInstance()

    wgpu.InstanceRequestAdapter(state.instance, nil, { callback = on_adapter })
}

cleanup :: proc() {
    defer glfw.Terminate()

    defer glfw.DestroyWindow(state.window)

    defer im.DestroyContext()

    defer imgui_impl_glfw.Shutdown()

    defer wgpu.InstanceRelease(state.instance)

    defer wgpu.AdapterRelease(state.adapter)
    defer wgpu.DeviceRelease(state.device)
    defer wgpu.SurfaceRelease(state.surface)
    defer wgpu.QueueRelease(state.queue)

    defer imgui_impl_wgpu.Shutdown()
}

render_ui :: proc(io : ^im.IO ) {
    imgui_impl_glfw.NewFrame()

    sz := linalg.to_u32(io.DisplaySize * io.DisplayFramebufferScale)
    if sz != ([2]u32{state.config.width, state.config.height}) {
        state.config.width  = sz.x
        state.config.height = sz.y
        wgpu.SurfaceConfigure(state.surface, &state.config)
    }

    imgui_impl_wgpu.NewFrame()
    im.NewFrame()

    draw_ui()

    im.Render()

    surface_texture := wgpu.SurfaceGetCurrentTexture(state.surface)
    defer wgpu.TextureRelease(surface_texture.texture)

    surface_view := wgpu.TextureCreateView(surface_texture.texture)
    defer wgpu.TextureViewRelease(surface_view)

    encoder := wgpu.DeviceCreateCommandEncoder(state.device)
    defer wgpu.CommandEncoderRelease(encoder)

    pass := wgpu.CommandEncoderBeginRenderPass(encoder, &{
        colorAttachmentCount = 1,
        colorAttachments     = &wgpu.RenderPassColorAttachment{
            view       = surface_view,
            loadOp     = .Clear,
            storeOp    = .Store,
            clearValue = { 0, 0, 0, 1 },
            depthSlice = wgpu.DEPTH_SLICE_UNDEFINED,
        },
    })
    defer wgpu.RenderPassEncoderRelease(pass)

    imgui_impl_wgpu.RenderDrawData(im.GetDrawData(), pass)
    wgpu.RenderPassEncoderEnd(pass)

    cmd_buffer := wgpu.CommandEncoderFinish(encoder)
    defer wgpu.CommandBufferRelease(cmd_buffer)

    wgpu.QueueSubmit(state.queue, { cmd_buffer })

    wgpu.SurfacePresent(state.surface)
}

on_adapter :: proc "c" (status: wgpu.RequestAdapterStatus, the_adapter: wgpu.Adapter, msg: string, user, _: rawptr) {
    context = state.ctx
    if status == .Success {
        state.adapter = the_adapter
        assert(state.adapter != nil)
        wgpu.AdapterRequestDevice(state.adapter, nil, { callback = on_device })
    } else {
        fmt.eprintfln("Could not get WebGPU adapter: %v: %v", status, msg)
        os.exit(1)
    }
}

on_device :: proc "c" (status: wgpu.RequestDeviceStatus, the_device: wgpu.Device, msg: string, user, _: rawptr) {
    context = state.ctx
    if status == .Success {
        state.device = the_device
    } else {
        fmt.eprintfln("Could not get WebGPU device: %v: %v", status, msg)
        os.exit(1)
    }

    assert(state.device != nil)

    state.surface = glfwglue.GetSurface(state.instance, state.window)

    state.queue = wgpu.DeviceGetQueue(state.device)

    surface_capabilities, _ := wgpu.SurfaceGetCapabilities(state.surface, state.adapter)
    assert(surface_capabilities.formatCount >= 1)
    // The first present mode is the preferred one
    preferred_surface_format := surface_capabilities.formats[0]

    state.config  = {
        device      = state.device,
        format      = preferred_surface_format,
        usage       = { .RenderAttachment },
        alphaMode   = .Opaque,
        presentMode = .Fifo,
    }

    init_info := imgui_impl_wgpu.INIT_INFO_DEFAULT
    init_info.Device = state.device
    init_info.NumFramesInFlight = 3
    init_info.RenderTargetFormat = preferred_surface_format

    imgui_impl_wgpu.Init(init_info)
}
