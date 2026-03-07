module NMM2TMS

using Dates
using DifferentialEquations
using Plots
using TOML

include("input.jl")
include("model.jl")
include("simulate.jl")
include("io.jl")
include("plotting.jl")

export load_config, run_from_config

"""
    run_from_config(config_path) -> (plot_path, params_path)

Load a TOML config, run the NMM2 simulation, save a response plot and a
parameter snapshot, and return both output paths.
"""
function run_from_config(config_path::AbstractString)
    config = load_config(config_path)
    sim = run_simulation(config)

    output_cfg = config["output"]
    plots_dir = output_cfg["plots_dir"]
    results_dir = output_cfg["results_dir"]
    ensure_dir(plots_dir)
    ensure_dir(results_dir)

    stamp = make_timestamp()
    plot_path = joinpath(plots_dir, stamp * "_v_phi.png")
    params_path = joinpath(results_dir, stamp * "_params.txt")

    save_response_plot(sim.solution, config, plot_path)
    dump_parameters(config, params_path)

    return plot_path, params_path
end

end
