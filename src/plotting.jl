"""
    save_response_plot(sol, config, output_path) -> output_path

Save a two-panel pulse-centered figure:
1) `v` with `I(t)` on a right-hand axis
2) `phi`
"""
function save_response_plot(sol, config::Dict{String,Any}, output_path::AbstractString)
    t_ms = 1e3 .* sol.t
    phi = sol[1, :]
    v = sol[2, :]

    input_cfg = config["input"]
    arrival_time_ms = haskey(input_cfg, "arrival_time_ms") ? Float64(input_cfg["arrival_time_ms"]) : Float64(input_cfg["t0_ms"])
    width_ms = Float64(input_cfg["width_ms"])
    amplitude = Float64(input_cfg["amplitude"])
    plot_cfg = haskey(config, "plot") ? config["plot"] : Dict{String,Any}()
    pre_pulse_ms = haskey(plot_cfg, "pre_pulse_ms") ? Float64(plot_cfg["pre_pulse_ms"]) : 50.0
    post_pulse_ms = haskey(plot_cfg, "post_pulse_ms") ? Float64(plot_cfg["post_pulse_ms"]) : 200.0

    # Pulse-centered axis improves visibility of short stimulation effects.
    t_rel_ms = t_ms .- arrival_time_ms
    I = [((tt >= 0.0) && (tt < width_ms)) ? amplitude : 0.0 for tt in t_rel_ms]
    idx = findall(tt -> (tt >= -pre_pulse_ms) && (tt <= post_pulse_ms), t_rel_ms)

    if isempty(idx)
        error("No simulation samples in requested plot window. Increase t_end_ms or adjust pre/post pulse window.")
    end

    t_plot = t_rel_ms[idx]
    v_plot = v[idx]
    phi_plot = phi[idx]
    I_plot = I[idx]

    p1 = plot(
        t_plot,
        v_plot;
        xlabel = "Time relative to pulse (ms)",
        ylabel = "v (mV)",
        title = "NMM2 Voltage and Stimulation Pulse",
        linewidth = 2,
        label = "v (mV)",
        legend = :topright,
    )
    p1_right = twinx(p1)
    plot!(
        p1_right,
        t_plot,
        I_plot;
        ylabel = "Input current (pA)",
        linewidth = 2,
        linestyle = :solid,
        color = :red,
        label = "I(t) rectangular pulse",
    )
    p2 = plot(
        t_plot,
        phi_plot;
        xlabel = "Time relative to pulse (ms)",
        ylabel = "phi (Hz)",
        title = "NMM2 Firing Rate",
        linewidth = 2,
        label = "phi (Hz)",
        legend = :topright,
    )

    fig = plot(p1, p2; layout = (2, 1), size = (1000, 700))
    savefig(fig, output_path)
    return output_path
end
