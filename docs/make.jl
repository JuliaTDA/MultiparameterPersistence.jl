using Documenter
using MultiparameterPersistence

DocMeta.setdocmeta!(MultiparameterPersistence, :DocTestSetup,
    :(using MultiparameterPersistence); recursive=true)

include("site.jl")

repo = "github.com/JuliaTDA/MultiparameterPersistence.jl"
branch = "main"
publish = get(ENV, "JULIATDA_DOCS_DEPLOY", "false") == "true"
previews = false
format = julia_tda_format(repo, branch, "Build finite bifiltrations and compute exact homology, Hilbert functions, Euler surfaces and slice barcodes in Julia."; publish, previews)

makedocs(;
    root=@__DIR__,
    modules=[MultiparameterPersistence],
    sitename="MultiparameterPersistence.jl",
    authors="G. Vituri and contributors",
    remotes=nothing,
    format,
    pages =[
        "Home" => "index.md",
        "A loop needs the right distance and level" => "examples/loop_window.md",
        "Function-Rips tutorial" => "tutorial.md",
        "Slice barcodes and Sublevel Flood" => "examples/slices_flood.md",
        "Understanding the invariants" => "invariants.md",
        "Signed measures and MLJ" => "measures.md",
        "Limits and reproducibility" => "practical.md",
        "API reference" => "api.md",
    ],
)

build = joinpath(@__DIR__, "build")
finish_julia_tda_docs(build)

if format.deploy_decision.all_ok
    DocumenterVitepress.deploydocs(; root=@__DIR__, repo, target=build, devbranch=branch, push_preview=previews)
end
