function make_timestamp()
    return Dates.format(Dates.now(), "yyyy-mm-dd_HHMMSS")
end

function ensure_dir(path::AbstractString)
    isdir(path) || mkpath(path)
    return path
end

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
