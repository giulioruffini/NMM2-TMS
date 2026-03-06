function rectangular_pulse(t::Float64, amplitude::Float64, t0::Float64, width::Float64)
    return (t >= t0 && t < (t0 + width)) ? amplitude : 0.0
end

function drive_current(t::Float64, input_params)
    if input_params.pulse_type != "rectangular"
        error("Unsupported pulse type: " * input_params.pulse_type)
    end

    return rectangular_pulse(t, input_params.amplitude, input_params.t0_s, input_params.width_s)
end
