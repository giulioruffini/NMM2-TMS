# NMM2-TMS (Julia)

Julia simulation of the NMM2 neural mass model under TMS-like current input, with:

- a **separate input module** (pulse generation),
- a **config-driven run** via TOML,
- timestamped outputs for both plots and parameter dumps.

The first implemented pulse is a **monophasic rectangular pulse** (default width `0.1 ms`) used directly as the model input current \(I(t)\).

## Reference

Model context and parameter ranges are based on your paper:

- [https://www.biorxiv.org/content/10.1101/2021.09.01.458563v7.full.pdf](https://www.biorxiv.org/content/10.1101/2021.09.01.458563v7.full.pdf)

## Equations

The implemented NMM2 ODE system is:

\[
\dot{\phi} = \frac{k}{c}\left(\frac{\Delta}{\pi c} + 2\phi v\right)
\]

\[
\dot{v} = \frac{k}{c}v^2 - \frac{\pi^2 c}{k}\phi^2 + \frac{1}{c}\left(\bar{\eta} + Js + I(t)\right)
\]

\[
\dot{s} = z
\]

\[
\dot{z} = a^2\phi - 2az - a^2s
\]

where the external stimulation current is a rectangular pulse:

\[
I_{\text{drive}}(t) =
\begin{cases}
A, & t_0 \le t < t_0 + w \\
0, & \text{otherwise}
\end{cases}
\]

- \(A\): pulse amplitude
- \(t_0\): pulse onset time
- \(w\): pulse width (default `0.1 ms`)

## Project Architecture

```text
NMM2-TMS/
├── Project.toml
├── Manifest.toml
├── run.jl
├── config/
│   └── default_config.toml
├── src/
│   ├── NMM2TMS.jl
│   ├── model.jl
│   ├── input.jl
│   ├── simulate.jl
│   ├── plotting.jl
│   └── io.jl
├── plots/      # generated .png files
└── results/    # generated parameter dump .txt files
```

### Module responsibilities

- `src/input.jl`
  - Pulse generators (currently rectangular)
  - Keeps stimulation input logic decoupled from neural model equations

- `src/model.jl`
  - NMM2 ODE (`nmm2_rhs!`)
  - Uses `I(t)` from the input subsystem in \(\dot{v}\)

- `src/simulate.jl`
  - Loads config
  - Converts config values to typed model/input tuples
  - Builds and solves `ODEProblem` with `DifferentialEquations.jl`
  - Enforces solver `tstops` at pulse onset/offset to resolve short discontinuous pulses

- `src/plotting.jl`
  - Produces a two-panel response plot:
    - top: `v(t)` plus stimulation current on a secondary y-axis
      - `I(t)` (rectangular pulse)
    - bottom: `phi(t)` (firing rate)
  - Uses pulse-centered time on x-axis and plots only a configurable window around pulse onset

- `src/io.jl`
  - Timestamp generation
  - Output directory creation
  - Parameter dump writing (`*_params.txt`)

- `src/NMM2TMS.jl`
  - Wires everything together with `run_from_config(config_path)`

- `run.jl`
  - Entry point
  - Activates/instantiates the environment
  - Loads default or user-provided config
  - Runs simulation and prints output file paths

## Configuration

Main config file: `config/default_config.toml`

Time units in config are in **milliseconds** where applicable (`*_ms` keys). Internally, the solver uses seconds.

### Sections

- `[model]`
  - `c`, `k`, `delta`, `eta_bar`, `J`, `a`

- `[input]`
  - `type`: currently `"rectangular"`
  - `amplitude`
  - `arrival_time_ms` (pulse onset time; legacy `t0_ms` is also accepted)
  - `width_ms`

- `[simulation]`
  - `t_end_ms`
  - `dt_save_ms`
  - `warmup_ms` (optional; zero-input settling phase before the plotted run)

- `[solver]`
  - `algorithm` (currently `"Tsit5"`)
  - `abstol`, `reltol`

- `[initial_conditions]`
  - `phi0`, `v0`, `s0`, `z0`

- `[output]`
  - `plots_dir`
  - `results_dir`

- `[plot]`
  - `pre_pulse_ms` (default `50.0`)
  - `post_pulse_ms` (default `200.0`)

## How to Run

From project root:

```bash
julia --project=. run.jl
```

This will:

1. activate and instantiate the project,
2. run simulation with `config/default_config.toml`,
3. save:
   - `plots/<timestamp>_v_phi.png`
   - `results/<timestamp>_params.txt`

If you observe dynamics before pulse arrival, increase `simulation.warmup_ms` so initial-condition transients decay before `t = 0` of the saved run.

### Use a custom config

```bash
NMM2_CONFIG=/absolute/path/to/my_config.toml julia --project=. run.jl
```

## Testing

Run the test suite from project root:

```bash
julia --project=. test/runtests.jl
```

## Outputs

- Plot file (PNG): two stacked panels
  - top panel: `v` plus `I(t)` on a right-axis current scale
  - bottom panel: `phi`
  - x-axis is time relative to pulse onset, in the window `[-pre_pulse_ms, post_pulse_ms]`
- Parameter dump (TXT): full parameter snapshot used for the run.

The timestamp format is:

```text
yyyy-mm-dd_HHMMSS
```

This allows straightforward matching between a plot and its parameter file.

## Extending to Biphasic/Triphasic Pulses

The code is already structured for this:

- Add new pulse definitions in `src/input.jl` (e.g., `biphasic_pulse`, `triphasic_pulse`)
- Dispatch in `drive_current` based on `input.type`
- Keep `src/model.jl` unchanged, since it only consumes `I(t)`

This preserves separation between stimulation waveform design and neural dynamics.
