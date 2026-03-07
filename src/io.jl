"""
    make_timestamp() -> String

Return a timestamp string suitable for output file names.
"""
function make_timestamp()
    return Dates.format(Dates.now(), "yyyy-mm-dd_HHMMSS")
end

"""
    ensure_dir(path) -> path

Create `path` if needed and return it.
"""
function ensure_dir(path::AbstractString)
    isdir(path) || mkpath(path)
    return path
end

"""
    dump_parameters(config, output_path) -> output_path

Write a sorted, human-readable snapshot of the full simulation config.
"""
function dump_parameters(config::Dict{String,Any}, output_path::AbstractString)
    open(output_path, "w") do io
        println(io, "NMM2-TMS simulation parameters")
        println(io, "timestamp = " * string(Dates.now()))
        println(io)

        for section in sort(collect(keys(config)))
            value = config[section]
            if !(value isa Dict{String,Any})
                println(io, section * " = " * string(value))
                continue
            end
            println(io, "[" * section * "]")
            for key in sort(collect(keys(value)))
                println(io, key * " = " * string(value[key]))
            end
            println(io)
        end
    end
    return output_path
end
