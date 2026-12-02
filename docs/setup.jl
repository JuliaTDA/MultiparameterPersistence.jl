using Pkg

all(==("--local"), ARGS) || error("Usage: julia docs/setup.jl [--local]")
Pkg.activate(@__DIR__)

root = dirname(@__DIR__)
workspace = dirname(root)
sources = (
    "MetricSpaces.jl" => "https://github.com/JuliaTDA/MetricSpaces.jl",
    "TDAmapper.jl" => "https://github.com/JuliaTDA/TDAmapper.jl",
    "TDAplots.jl" => "https://github.com/JuliaTDA/TDAplots.jl",
    "TDAPersistenceDiagrams.jl" => "https://github.com/JuliaTDA/PersistenceDiagrams.jl",
    "TDARipserer.jl" => "https://github.com/JuliaTDA/Ripserer.jl",
)
specs = if "--local" in ARGS
    paths = [joinpath(workspace, name) for (name, _) in sources]
    all(path -> isfile(joinpath(path, "Project.toml")), paths) ||
        error("Missing local documentation packages: ", join(filter(p -> !isfile(joinpath(p, "Project.toml")), paths), ", "))
    [PackageSpec(; path) for path in paths]
else
    [PackageSpec(; url) for (_, url) in sources]
end

push!(specs, PackageSpec(path=root))
Pkg.develop(specs; shared=false)
Pkg.instantiate()
