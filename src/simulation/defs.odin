package simulation

// Put these into relevant files later

World :: struct {
    using grid: SpatialGrid,
    using substrate: SubstrateSettings,
    cells: #soa[dynamic]Cell,
}

Cell :: struct {
    col: [3]f32,
    pos, vel, force: [2]f32,
    mass, radius: f32,
    mode_index: u8,
    genome: Genome,
}

Genome :: struct {
    modes: [dynamic]Mode, // Not sure if this should be SoA or not
}

Mode :: struct {
    split_mass, split_ratio, nutrient_priority: f32,
    split_angle, child_a_angle, child_b_angle: f32,
    link_length, link_stiffness, collision_stiffness: f32,
    child_a_mode, child_b_mode: u8,
    prioritise, make_link, child_a_keep_link, child_b_keep_link: bool // TODO: use bitfield instead of bools
}

MAX_CELLS_PER_TILE :: 16
Tile :: struct {
    cell_indices: [dynamic; MAX_CELLS_PER_TILE]u32,
}

SpatialGrid :: struct {
    world_size: f32,
    tile_size: f32,
    tile_count: u32,
    tiles: #soa[dynamic]Tile,
}

SubstrateSettings :: struct {
    mutation_rate, light_intensity, light_range, gravity, density, density_gradient, salinity: f32
}