using Pkg

all(==("--local"), ARGS) || error("Usage: julia docs/setup.jl [--local]")
Pkg.activate(@__DIR__)

root = dirname(@__DIR__)
workspace = dirname(root)
sources = (
    "TDAPersistenceDiagrams.jl" => "https://github.com/JuliaTDA/PersistenceDiagrams.jl",
    "TDARipserer.jl" => "https://github.com/JuliaTDA/Ripserer.jl",
)
specs = if "--local" in ARGS
    paths = [joinpath(workspace, name) for (name, _) in sources]
    all(path -> isfile(joinpath(path, "Project.toml")), paths) ||
        error("Clone TDAPersistenceDiagrams.jl and TDARipserer.jl beside this package")
    [PackageSpec(; path) for path in paths]
else
    [PackageSpec(; url) for (_, url) in sources]
end

push!(specs, PackageSpec(path=root))
Pkg.develop(specs; shared=false)
Pkg.instantiate()
