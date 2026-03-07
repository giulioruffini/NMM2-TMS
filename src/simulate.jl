"""
    load_config(path) -> Dict{String,Any}

Parse a TOML configuration file from disk.
"""
function load_config(path::AbstractString)
    return TOML.parsefile(path)
end

"""
    select_solver(name)

Return the DifferentialEquations solver object configured by name.
"""
function select_solver(name::AbstractString)
    if name == "Tsit5"
        return Tsit5()
    end
    error("Unsupported solver algorithm: " * name)
end

"""
    run_simulation(config) -> NamedTuple

Build and solve the NMM2 ODE problem from a config dictionary.
Supports an optional zero-input warm-up phase to remove transients and
enforces `tstops` at pulse onset/offset to resolve pulse discontinuities.
"""
function run_simulation(config::Dict{String,Any})
    model_cfg = config["model"]
    input_cfg = config["input"]
    sim_cfg = config["simulation"]
    init_cfg = config["initial_conditions"]
    solver_cfg = config["solver"]

    t_end_s = 1e-3 * Float64(sim_cfg["t_end_ms"])
    save_dt_s = 1e-3 * Float64(sim_cfg["dt_save_ms"])
    warmup_s = haskey(sim_cfg, "warmup_ms") ? 1e-3 * Float64(sim_cfg["warmup_ms"]) : 0.0

    u0 = [
        Float64(init_cfg["phi0"]),
        Float64(init_cfg["v0"]),
        Float64(init_cfg["s0"]),
        Float64(init_cfg["z0"]),
    ]

    model_params = (
        c = Float64(model_cfg["c"]),
        k = Float64(model_cfg["k"]),
        delta = Float64(model_cfg["delta"]),
        eta_bar = Float64(model_cfg["eta_bar"]),
        J = Float64(model_cfg["J"]),
        a = Float64(model_cfg["a"]),
    )
    t0_ms = haskey(input_cfg, "arrival_time_ms") ? Float64(input_cfg["arrival_time_ms"]) : Float64(input_cfg["t0_ms"])

    input_params = (
        pulse_type = String(input_cfg["type"]),
        amplitude = Float64(input_cfg["amplitude"]),
        t0_s = 1e-3 * t0_ms,
        width_s = 1e-3 * Float64(input_cfg["width_ms"]),
    )

    alg = select_solver(String(solver_cfg["algorithm"]))
    p = (model = model_params, input = input_params)
    u0_main = u0

    if warmup_s > 0.0
        # Warm-up with zero stimulation to remove initial-condition transients.
        input_params_warmup = (
            pulse_type = input_params.pulse_type,
            amplitude = 0.0,
            t0_s = input_params.t0_s,
            width_s = input_params.width_s,
        )
        p_warmup = (model = model_params, input = input_params_warmup)
        prob_warmup = ODEProblem(nmm2_rhs!, u0, (0.0, warmup_s), p_warmup)
        sol_warmup = solve(
            prob_warmup,
            alg;
            abstol = Float64(solver_cfg["abstol"]),
            reltol = Float64(solver_cfg["reltol"]),
            save_everystep = false,
        )
        u0_main = sol_warmup.u[end]
    end

    prob = ODEProblem(nmm2_rhs!, u0_main, (0.0, t_end_s), p)
    # Force integration steps at pulse edges to capture the rectangular jump.
    tstop_candidates = [input_params.t0_s, input_params.t0_s + input_params.width_s]
    tstops = sort([t for t in tstop_candidates if t > 0.0 && t < t_end_s])
    sol = solve(
        prob,
        alg;
        saveat = save_dt_s,
        abstol = Float64(solver_cfg["abstol"]),
        reltol = Float64(solver_cfg["reltol"]),
        tstops = tstops,
    )

    return (solution = sol, config = config)
end
