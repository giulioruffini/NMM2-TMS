"""
    rectangular_pulse(t, amplitude, t0, width) -> Float64

Monophasic rectangular pulse in seconds. Returns `amplitude` for
`t0 <= t < t0 + width`, and `0.0` otherwise.
"""
function rectangular_pulse(t::Float64, amplitude::Float64, t0::Float64, width::Float64)
    return (t >= t0 && t < (t0 + width)) ? amplitude : 0.0
end

"""
    drive_current(t, input_params) -> Float64

Dispatch stimulation current generation based on `input_params.pulse_type`.
Currently supports only `"rectangular"`.
"""
function drive_current(t::Float64, input_params)
    if input_params.pulse_type != "rectangular"
        error("Unsupported pulse type: " * input_params.pulse_type)
    end

    return rectangular_pulse(t, input_params.amplitude, input_params.t0_s, input_params.width_s)
end
