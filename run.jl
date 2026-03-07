import Pkg

# Ensure dependencies are available for one-command runs.
Pkg.activate(@__DIR__)
Pkg.instantiate()

include(joinpath(@__DIR__, "src", "NMM2TMS.jl"))
using .NMM2TMS

default_config = joinpath(@__DIR__, "config", "default_config.toml")
# Override config path with NMM2_CONFIG if provided.
config_path = get(ENV, "NMM2_CONFIG", default_config)

plot_path, params_path = run_from_config(config_path)

println("Saved plot: " * plot_path)
println("Saved parameter dump: " * params_path)
