"""
    nmm2_rhs!(du, u, p, t)

Right-hand side of the NMM2 ODE system.
State vector is `u = [phi, v, s, z]`.
External stimulation enters directly as `I(t)` in `dv/dt`.
"""
function nmm2_rhs!(du, u, p, t)
    model_params = p.model
    input_params = p.input

    phi = u[1]
    v = u[2]
    s = u[3]
    z = u[4]
    I = drive_current(t, input_params)

    c = model_params.c
    k = model_params.k
    delta = model_params.delta
    eta_bar = model_params.eta_bar
    J = model_params.J
    a = model_params.a

    du[1] = (k / c) * (delta / (pi * c) + 2.0 * phi * v)
    du[2] = (k / c) * (v^2) - (pi^2 * c / k) * (phi^2) + (eta_bar + J * s + I) / c
    du[3] = z
    du[4] = a^2 * phi - 2.0 * a * z - a^2 * s

    return nothing
end
