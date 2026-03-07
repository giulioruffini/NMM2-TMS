using Test
using TOML

include(joinpath(@__DIR__, "..", "src", "NMM2TMS.jl"))
using .NMM2TMS

@testset "Input pulse helpers" begin
    @test NMM2TMS.rectangular_pulse(0.000, 2.0, 0.001, 0.001) == 0.0
    @test NMM2TMS.rectangular_pulse(0.001, 2.0, 0.001, 0.001) == 2.0
    @test NMM2TMS.rectangular_pulse(0.0015, 2.0, 0.001, 0.001) == 2.0
    @test NMM2TMS.rectangular_pulse(0.002, 2.0, 0.001, 0.001) == 0.0

    input_params = (pulse_type = "rectangular", amplitude = 3.0, t0_s = 0.01, width_s = 0.005)
    @test NMM2TMS.drive_current(0.0, input_params) == 0.0
    @test NMM2TMS.drive_current(0.011, input_params) == 3.0
    @test NMM2TMS.drive_current(0.016, input_params) == 0.0

    @test_throws ErrorException NMM2TMS.drive_current(0.0, (pulse_type = "unsupported", amplitude = 1.0, t0_s = 0.0, width_s = 0.1))
end

@testset "Simulation run" begin
    cfg = NMM2TMS.load_config(joinpath(@__DIR__, "..", "config", "default_config.toml"))
    cfg["simulation"]["t_end_ms"] = 40.0
    cfg["simulation"]["dt_save_ms"] = 0.1
    cfg["simulation"]["warmup_ms"] = 50.0
    cfg["input"]["arrival_time_ms"] = 20.0
    cfg["input"]["width_ms"] = 1.0

    sim = NMM2TMS.run_simulation(cfg)
    sol = sim.solution

    @test length(sol.t) > 10
    @test all(isfinite, sol[1, :])
    @test all(isfinite, sol[2, :])
    @test all(isfinite, sol[3, :])
    @test all(isfinite, sol[4, :])
end

@testset "End-to-end artifacts" begin
    cfg = NMM2TMS.load_config(joinpath(@__DIR__, "..", "config", "default_config.toml"))
    cfg["simulation"]["t_end_ms"] = 30.0
    cfg["simulation"]["dt_save_ms"] = 0.2
    cfg["simulation"]["warmup_ms"] = 20.0
    cfg["input"]["arrival_time_ms"] = 10.0
    cfg["input"]["width_ms"] = 1.0

    mktempdir() do tmp
        plots_dir = joinpath(tmp, "plots")
        results_dir = joinpath(tmp, "results")
        cfg["output"]["plots_dir"] = plots_dir
        cfg["output"]["results_dir"] = results_dir

        cfg_path = joinpath(tmp, "test_config.toml")
        open(cfg_path, "w") do io
            TOML.print(io, cfg)
        end

        plot_path, params_path = NMM2TMS.run_from_config(cfg_path)
        @test isfile(plot_path)
        @test isfile(params_path)

        txt = read(params_path, String)
        @test occursin("[model]", txt)
        @test occursin("[input]", txt)
    end
end
